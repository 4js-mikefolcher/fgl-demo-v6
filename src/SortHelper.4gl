PRIVATE CONSTANT cSelectImage = "fa-check-square-o"
PRIVATE CONSTANT cUnselectImage = "fa-square-o"
PRIVATE CONSTANT cSortAscImage = "fa-sort-asc"
PRIVATE CONSTANT cSortDescImage = "fa-sort-desc"
PRIVATE CONSTANT cEmptyImage = ""

PUBLIC TYPE TSortDirection TINYINT
PUBLIC CONSTANT cSortAscending = 0
PUBLIC CONSTANT cSortDescending = 1

PUBLIC TYPE TSortRec RECORD
   sortColumn STRING,
   sortType TSortDirection
END RECORD

PUBLIC TYPE TSortOrder DYNAMIC ARRAY OF TSortRec

PRIVATE TYPE TDisplayRec RECORD
   colTitle STRING,
   colName STRING,
   selectImage STRING,
   directionImage STRING
END RECORD

PRIVATE TYPE TDisplayList DYNAMIC ARRAY OF TDisplayRec

PUBLIC FUNCTION userSortPrompt(
   columnTitles DYNAMIC ARRAY OF STRING,
   recNode om.DomNode
) RETURNS TSortOrder
   DEFINE displayList TDisplayList
   DEFINE sortList TSortOrder

   VAR columnNames = getColumnList(recNode)
   IF columnNames.getLength() != columnTitles.getLength() THEN
      #This is a problem, but it could happen with phantom fields
      RETURN sortList
   END IF
   VAR idx = 0
   FOR idx = 1 TO columnTitles.getLength()
      LET displayList[idx].colName = columnNames[idx]
      LET displayList[idx].colTitle = columnTitles[idx]
      LET displayList[idx].selectImage = cUnselectImage
      LET displayList[idx].directionImage = cEmptyImage
   END FOR

   OPEN WINDOW sortWindow WITH FORM "UserSort"

   VAR dragSeen = FALSE
   VAR dnd ui.DragDrop
   DISPLAY ARRAY displayList TO s_table.*
      ATTRIBUTES(UNBUFFERED)

      ON DRAG_START(dnd)
         LET dragSeen = TRUE

      ON DRAG_FINISHED(dnd)
         LET dragSeen = FALSE

      ON DRAG_ENTER(dnd)
         -- disable drag from an external source
         IF NOT dragSeen THEN
            CALL dnd.setOperation(NULL)
         END IF

      ON DROP(dnd)
         CALL dnd.dropInternal()

      ON ACTION SELECT
         LET idx = arr_curr()
         IF displayList[idx].selectImage == cUnselectImage THEN
            LET displayList[idx].selectImage = cSelectImage
            LET displayList[idx].directionImage = cSortAscImage
         ELSE
            LET displayList[idx].selectImage = cUnselectImage
            LET displayList[idx].directionImage = cEmptyImage
         END IF

      ON ACTION direction
         LET idx = arr_curr()
         IF displayList[idx].selectImage == cSelectImage THEN
            IF displayList[idx].directionImage == cSortAscImage THEN
               LET displayList[idx].directionImage = cSortDescImage
            ELSE
               LET displayList[idx].directionImage = cSortAscImage
            END IF
         END IF

      ON ACTION ACCEPT
         ACCEPT DISPLAY

      ON ACTION CANCEL
         LET int_flag = TRUE
         EXIT DISPLAY

      AFTER DISPLAY
         CALL sortList.clear()
         FOR idx = 1 TO displayList.getLength()
            IF displayList[idx].selectImage == cSelectImage THEN
               VAR sortIdx = sortList.getLength() + 1
               LET sortList[sortIdx].sortColumn = displayList[idx].colName
               LET sortList[sortIdx].sortType = IIF(
                  (displayList[idx].directionImage == cSortAscImage),
                  cSortAscending,
                  cSortDescending
               )
            END IF
         END FOR

   END DISPLAY

   CLOSE WINDOW sortWindow

   IF int_flag THEN
      CALL sortList.clear()
      LET int_flag = FALSE
   END IF
   RETURN sortList

END FUNCTION #userSortPrompt

PUBLIC FUNCTION setTableSort(dlg ui.Dialog, prefix STRING, sortList TSortOrder) RETURNS ()

   VAR idx = 0
   FOR idx = 1 TO sortList.getLength()

      IF idx == 1 THEN
         CALL dlg.setGroupBy(SFMT("%1.%2", prefix, sortList[idx].sortColumn))
      ELSE
         CALL dlg.addGroupBy(SFMT("%1.%2", prefix, sortList[idx].sortColumn))
      END IF
      VAR sortDesc = (sortList[idx].sortType == cSortDescending)
      CALL dlg.setGroupByDesc(SFMT("%1.%2", prefix, sortList[idx].sortColumn), sortDesc)

   END FOR

END FUNCTION #setTableSort

PUBLIC FUNCTION getColumnList(parentNode om.DomNode)
	RETURNS (DYNAMIC ARRAY OF STRING)
	DEFINE nodeList om.NodeList
	DEFINE idx INTEGER
	DEFINE fieldNode om.DomNode
   DEFINE columnList DYNAMIC ARRAY OF STRING

	CALL columnList.clear()
	LET nodeList = parentNode.selectByTagName("Field")
	FOR idx = 1 TO nodeList.getLength()
      LET fieldNode = nodeList.item(idx)
		LET columnList[idx] = fieldNode.getAttribute("name")
	END FOR

   RETURN columnList

END FUNCTION #getColumnList