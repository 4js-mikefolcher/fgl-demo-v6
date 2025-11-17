PACKAGE com.fourjs.poiapi

IMPORT util
IMPORT FGL com.fourjs.poiapi.fgl_spreadsheet_helper
IMPORT FGL com.fourjs.poiapi.fgl_spreadsheet_xapi

PRIVATE TYPE TColumnMetaInfo RECORD
	colTitle 	STRING,
	colType  	STRING,
	colName  	STRING,
	colIdx   	INTEGER,
	colPosition INTEGER,
	colHidden   BOOLEAN,
	colAggType  STRING,
	fieldIdx    INTEGER
END RECORD

PRIVATE TYPE TSortDataStore RECORD
   sortField STRING,
   sortType STRING,
	stringField STRING,
	numberField DECIMAL(20),
	dateField DATE,
	datetimeField DATETIME YEAR TO FRACTION (5)
END RECORD

PRIVATE TYPE TDataSort RECORD
	sortData DYNAMIC ARRAY OF TSortDataStore,
	jsonRow util.JSONObject,
   sortString STRING
END RECORD

PRIVATE TYPE TTableSort RECORD
	colIdx INTEGER,
	sortOrder STRING,
	colPosition INTEGER,
   colName STRING
END RECORD

PRIVATE TYPE TTableSortList DYNAMIC ARRAY OF TTableSort

PUBLIC FUNCTION tableExcelExport(tableName STRING, jsonData util.JSONArray) RETURNS (STRING)
	DEFINE columnHeaders DYNAMIC ARRAY OF TColumnInfo
	DEFINE excelApi TSpreadsheetXtend
	DEFINE columnInfo TColumnMetaInfo
	DEFINE colInfoList DYNAMIC ARRAY OF TColumnMetaInfo
   DEFINE dataSortList DYNAMIC ARRAY OF TDataSort
   DEFINE colSortList TTableSortList

	VAR winElement = ui.Window.getCurrent()
	VAR root = winElement.getForm().getNode()
	VAR tableList = root.selectByTagName("Table")

	VAR tableNode om.DomNode = NULL
	VAR idx = 0
	VAR tableFound = FALSE
	FOR idx = 1 TO tableList.getLength()
		LET tableNode = tableList.item(idx)
		IF tableNode.getAttribute("tabName") == tableName THEN
			LET tableFound = TRUE
			EXIT FOR
		END IF
	END FOR

	IF tableFound THEN

      #Get sort table from the table node and convert the string to an array
      VAR sortSpec = NVL(tableNode.getAttribute("sortSpec"), "none")
      LET colSortList = splitToSortList(sortSpec)

		VAR fieldIdx = 0
		VAR minIdx = 0

		#Get the header information
		FOR idx = 1 TO tableNode.getChildCount()

			CALL debugOutput(SFMT("Header Column # %1", idx))

			#Get a reference to the table node
			VAR columnNode = tableNode.getChildByIndex(idx)
			IF columnNode.getTagName() == "PhantomColumn" THEN
				#Skip the column if it's a Phantom Column
				CONTINUE FOR
			END IF

			LET fieldIdx += 1
			INITIALIZE columnInfo.* TO NULL

			#Put the attributes we need into the columnInfo record
			CALL columnInfo.setFromNode(columnNode)
			LET columnInfo.colIdx = idx
			LET columnInfo.fieldIdx = fieldIdx

			#Add to the column header array, using the position from the AUI tree
			LET columnHeaders[columnInfo.colPosition].colTitle = columnInfo.colTitle
			LET columnHeaders[columnInfo.colPosition].colCalc = getAggregateType(columnInfo.colAggType)

			#Add to the column info array
			LET colInfoList[columnInfo.colPosition] = columnInfo

			IF minIdx == 0 OR columnInfo.colPosition < minIdx THEN
				LET minIdx = columnInfo.colPosition
			END IF

			CALL debugOutput(SFMT("Column Title: %1", columnInfo.colTitle))
			CALL debugOutput(SFMT("Column Aggregate Type: %1", columnInfo.colAggType))
			CALL debugOutput(SFMT("Column Position: %1", columnInfo.colPosition))

		END FOR

		LET idx = 1
		WHILE idx < minIdx
			#Fix indexing issue with tabIndex
			CALL colInfoList.deleteElement(idx)
			CALL columnHeaders.deleteElement(idx)
			LET minIdx -= 1
		END WHILE

		#Prune hidden columns from the colInfoList
		WHILE (idx := colInfoList.search("colHidden", TRUE)) > 0
				CALL colInfoList.deleteElement(idx)
				CALL columnHeaders.deleteElement(idx)
		END WHILE

		#Initialize the excel document
		CALL excelApi.init()
		CALL excelApi.setColumnInfo(columnHeaders)
		CALL excelApi.setTitle("Table Export")
		CALL excelApi.addSubTitle(winElement.getText())
		VAR recDef = om.DomDocument.create("Record").getDocumentElement()

		#Get the table data
		LET idx = 1
		VAR valueIdx = 1

		#Loop through each row of data
		FOR valueIdx = 1 TO jsonData.getLength()
			VAR jsonRow = util.JSONObject.create()
			VAR dataRow util.JSONObject = jsonData.get(valueIdx)

			CALL debugOutput(SFMT("Data Row:\n%1", util.JSON.format(dataRow.toString())))

         VAR sortData DYNAMIC ARRAY OF TSortDataStore

			#Loop through each column in the colInfoList array
			FOR idx = 1 TO colInfoList.getLength()
				VAR dataName STRING = dataRow.name(colInfoList[idx].colIdx)
				VAR dataValue STRING = dataRow.get(dataName)

				CALL debugOutput(SFMT("dataName: %1", dataName))
				CALL debugOutput(SFMT("dataValue: %1", dataValue))
				CALL jsonRow.put(colInfoList[idx].colName, dataValue)

				#For the first row, build the field type XML structure
				IF valueIdx == 1 THEN
					#Add column metadata on the first row only
					VAR child = recDef.createChild("Field")
					CALL child.setAttribute("name", colInfoList[idx].colName)
					CALL child.setAttribute("type", colInfoList[idx].colType)
				END IF

				#If the data is sorted on the frontend, get the sort data for the column (if it's sorted)
            IF colSortList.getLength() > 0 THEN
               VAR sortIdx = getSortIdx(colSortList, colInfoList[idx].colName)
               IF sortIdx > 0 THEN
                  CALL sortData[sortIdx].setInfo(dataValue, colInfoList[idx].colType, colSortList[sortIdx].sortOrder)
               END IF
            END IF
			END FOR

			#Set the record definition when we are on the first row
			IF valueIdx == 1 THEN
				CALL excelApi.setRecordDefinition(recDef)
				CALL debugOutput(recDef.toString())
			END IF

			CALL debugOutput(SFMT("Excel JSON Row:\n%1", util.JSON.format(jsonRow.toString())))

         IF colSortList.getLength() > 0 THEN
				#If sort is specified in the front-end, save the jsonRow in the dataSortList as well as a stringified version
            LET dataSortList[valueIdx].jsonRow = jsonRow
            LET dataSortList[valueIdx].sortData = sortData
            LET dataSortList[valueIdx].sortString = util.JSONArray.fromFGL(sortData).toString()
			ELSE
				#If no sort is specified on the front-end, add the row to the Excel API
				CALL excelApi.addDataRow(jsonRow)
			END IF
		END FOR

      IF colSortList.getLength() > 0 THEN
			#If sorted on the front-end, sort the dataSortList and make a second pass to add to the excel sheet
         CALL dataSortList.sortByComparisonFunction("sortString", FALSE, FUNCTION multiColumnSort)
         FOR idx = 1 TO dataSortList.getLength()
				CALL excelApi.addDataRow(dataSortList[idx].jsonRow)
			END FOR
		END IF

	END IF

	#Get the Excel file path
	VAR excelFilename = ""
	IF excelApi.createSpreadsheet() THEN
		LET excelFilename = excelApi.getFilename()
	END IF

	#Return the Excel file path
	RETURN excelFilename

END FUNCTION #tableExcelExport

PRIVATE FUNCTION getAggregateType(aggregateType STRING) RETURNS STRING

	VAR excelFormula = cExcelNone
	CASE aggregateType.toUpperCase()
		WHEN "SUM"
			LET excelFormula = cExcelSum
		WHEN "AVG"
			LET excelFormula = cExcelAvg
		WHEN "MIN"
			LET excelFormula = cExcelMin
		WHEN "MAX"
			LET excelFormula = cExcelMax
		WHEN "COUNT"
			LET excelFormula = cExcelCount
		OTHERWISE
			LET excelFormula = cExcelNone
	END CASE

	RETURN excelFormula

END FUNCTION #getAggregateType

PRIVATE FUNCTION (self TColumnMetaInfo) setFromNode(node om.DomNode) RETURNS ()

	#Get the attributes we need
	LET self.colTitle = node.getAttribute("text")
	LET self.colType = node.getAttribute("varType")
	LET self.colHidden = IIF(node.getAttribute("hidden") > 0, TRUE, FALSE)
	LET self.colName = node.getAttribute("colName")
	LET self.colPosition = node.getAttribute("tabIndex")
	LET self.colAggType = NVL(node.getAttribute("aggregateType"), "none")

END FUNCTION #setFromNode

PRIVATE FUNCTION (self TSortDataStore) setInfo(dataValue STRING, dataType STRING, sortType STRING) RETURNS ()

	CASE
		WHEN dataType MATCHES "DEC*"
			LET self.numberField = dataValue
			LET self.sortField = "numberField"
		WHEN dataType MATCHES "*INT*"
			LET self.numberField = dataValue
			LET self.sortField = "numberField"
		WHEN dataType MATCHES "*FLOAT*"
			LET self.numberField = dataValue
			LET self.sortField = "numberField"
		WHEN dataType MATCHES "MONEY*"
			LET self.numberField = dataValue
			LET self.sortField = "numberField"
		OTHERWISE
			LET self.stringField = dataValue
			LET self.sortField = "stringField"
	END CASE
   LET self.sortType = sortType

END FUNCTION #setInfo

PRIVATE CONSTANT cDebugMode = FALSE
PRIVATE FUNCTION debugOutput(outputMessage STRING) RETURNS ()

	IF cDebugMode THEN
		DISPLAY outputMessage
	END IF

END FUNCTION #debugOutput

PRIVATE FUNCTION splitToSortList(sortSpec STRING) RETURNS (TTableSortList)
   DEFINE sortList TTableSortList

   VAR list = sortSpec.split(`\s+`)
   VAR idx = 0
   FOR idx = 1 TO list.getLength()

      VAR item = list[idx]
      VAR parts = item.split(`[:]`)
      IF parts.getLength() < 2 THEN
         CONTINUE FOR
      END IF

      VAR sortIdx = sortList.getLength() + 1
      LET sortList[sortIdx].colName = parts[1]
      IF parts[2].getCharAt(1) == "-" THEN
         LET sortList[sortIdx].sortOrder = "desc"
      ELSE
         LET sortList[sortIdx].sortOrder = "asc"
      END IF

   END FOR

   RETURN sortList

END FUNCTION #splitToSortList

PRIVATE FUNCTION getSortIdx(colSortList TTableSortList, colName STRING) RETURNS (INTEGER)

   RETURN colSortList.search("colName", colName)

END FUNCTION #getSortIdx

PRIVATE FUNCTION multiColumnSort(s1 STRING, s2 STRING) RETURNS (INTEGER)

   VAR sortList1 DYNAMIC ARRAY OF TSortDataStore
   VAR sortList2 DYNAMIC ARRAY OF TSortDataStore

   CALL util.JSONArray.parse(s1).toFGL(sortList1)
   CALL util.JSONArray.parse(s2).toFGL(sortList2)

   VAR sortValue = 0

   IF sortList1.getLength() != sortList2.getLength() THEN
      RETURN sortValue
   END IF

   VAR idx = 0
   FOR idx = 1 TO sortList1.getLength()

   	CASE sortList1[idx].sortField
         WHEN "numberField"
            CASE
               WHEN sortList1[idx].numberField IS NULL AND sortList2[idx].numberField IS NOT NULL
                  LET sortValue = -1
               WHEN sortList1[idx].numberField IS NOT NULL AND sortList2[idx].numberField IS NULL
                  LET sortValue = 1
               WHEN sortList1[idx].numberField < sortList2[idx].numberField
                  LET sortValue = -1
               WHEN sortList1[idx].numberField > sortList2[idx].numberField
                  LET sortValue = 1
            END CASE
			WHEN "stringField"
            LET sortValue = util.Strings.collate(sortList1[idx].stringField, sortList2[idx].stringField)
      END CASE
      IF sortValue != 0 THEN
         IF sortList1[idx].sortType == "desc" THEN
            LET sortValue *= -1
         END IF
         EXIT FOR
      END IF

   END FOR
   RETURN sortValue

END FUNCTION #multiColumnSort
