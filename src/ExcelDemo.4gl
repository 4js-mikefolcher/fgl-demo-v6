IMPORT util

IMPORT FGL com.fourjs.poiapi.fgl_table_export
IMPORT FGL ProgramInit
IMPORT FGL ProgramMgr
IMPORT FGL SortHelper

PRIVATE TYPE TData RECORD
	stringField STRING,
	numericString STRING,
	moneyField MONEY(12,2),
	decimalField DECIMAL(8,4),
	integerField INTEGER,
	smallintField SMALLINT,
	dateField DATE,
	datetimeField DATETIME YEAR TO SECOND,
	datetimeField2 DATETIME YEAR TO MINUTE,
	datetimeField3 DATETIME HOUR TO SECOND,
	datetimeField4 DATETIME HOUR TO MINUTE,
	charField CHAR(35),
	varcharField VARCHAR(100),
	floatField FLOAT,
	smallfloatField SMALLFLOAT,
	booleanField BOOLEAN
END RECORD

DEFINE dataList DYNAMIC ARRAY OF TData
DEFINE dataRec TData

MAIN

   CALL ProgramInit.initLogging()
   CALL ProgramInit.initUI()
   CALL ProgramInit.initApp(ProgramMgr.getAppInfo())

   CALL excelTable()

END MAIN

PRIVATE FUNCTION excelTable() RETURNS ()

	OPEN WINDOW excelTableWindow WITH FORM "fgl_excel_form"
   CALL loadData()

	DISPLAY ARRAY dataList TO s_table.*

		ON ACTION CANCEL
			EXIT DISPLAY

      ON ACTION CLOSE
			EXIT DISPLAY

		ON ACTION export_to_excel ATTRIBUTES(TEXT="Export to Excel", IMAGE="fa-file-excel-o")
			VAR filename = tableExcelExport("s_table", util.JSONArray.fromFGL(dataList))
			CALL displayFile(filename)

      ON ACTION user_sort ATTRIBUTES(TEXT="Sort", IMAGE="fa-sort")
         VAR sortList = SortHelper.userSortPrompt(
            columnInfoArray(),
            base.TypeInfo.create(dataRec)
         )
         IF sortList.getLength() > 0 THEN
            CALL SortHelper.setTableSort(DIALOG, "s_table", sortList)
         END IF

		AFTER DISPLAY
			CONTINUE DISPLAY

	END DISPLAY

	CLOSE WINDOW excelTableWindow

END FUNCTION #excelTable

PRIVATE FUNCTION loadData() RETURNS ()

   VAR idx = 0
	FOR idx = 1 TO 100
		LET dataRec.stringField = SFMT("Row #%1", idx)
		LET dataRec.numericString = idx USING "&&&&&&&&&"
		LET dataRec.charField = SFMT("%1 x %1 y %1 z %1", idx)
		LET dataRec.varcharField = SFMT("'%1' '%1' '%1' '%1'", ASCII(idx + 32))
		LET dataRec.booleanField = idx MOD 2
		LET dataRec.dateField = TODAY - idx UNITS DAY
		LET dataRec.datetimeField = CURRENT YEAR TO SECOND
		LET dataRec.datetimeField2 = CURRENT YEAR TO MINUTE
		LET dataRec.datetimeField3 = CURRENT HOUR TO SECOND
		LET dataRec.datetimeField4 = CURRENT HOUR TO MINUTE
		IF dataRec.booleanField THEN
			#odd
			LET dataRec.smallintField = -1 * idx
			LET dataRec.integerField = -2 * idx
			LET dataRec.floatField = -7.17 * idx
			LET dataRec.smallfloatField = -1.1 * idx
			LET dataRec.moneyField = -11.69 * idx
			LET dataRec.decimalField = -13.3954 * idx
		ELSE
			#even
			LET dataRec.smallintField = idx
			LET dataRec.integerField = 2 * idx
			LET dataRec.floatField = 7.153 * idx
			LET dataRec.smallfloatField = 1.1 * idx
			LET dataRec.moneyField = 11.9 * idx
			LET dataRec.decimalField = 13.3954 * idx
		END IF
		IF idx MOD 11 == 0 THEN
			LET dataRec.dateField = NULL
			LET dataRec.datetimeField = NULL
			LET dataRec.datetimeField2 = NULL
			LET dataRec.datetimeField3 = NULL
			LET dataRec.datetimeField4 = NULL
		END IF
		LET dataList[idx] = dataRec
	END FOR

END FUNCTION #loadData

PRIVATE FUNCTION displayFile(excelFilename STRING) RETURNS ()

   VAR appTitle = ui.Interface.getText()
   CALL fgl_putfile(excelFilename, SFMT("%1.xlsx", appTitle))

END FUNCTION #displayFile

PRIVATE FUNCTION columnInfoArray() RETURNS (DYNAMIC ARRAY OF STRING)
   DEFINE colInfoArray DYNAMIC ARRAY OF STRING= [
      "String",
      "Numeric String",
      "Money",
      "Decimal",
      "Integer",
      "Small Integer",
      "Date",
      "Datetime Year to Second",
      "Datetime Year to Minute",
      "Datetime Hour to Second",
      "Datetime Hour to Minute",
      "Char",
      "Varchar",
      "Float",
      "Small Float",
      "Boolean"
	]

   RETURN colInfoArray

END FUNCTION #columnInfoArray