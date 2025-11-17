IMPORT util

IMPORT FGL ProgramInit
IMPORT FGL ProgramMgr
IMPORT FGL FavoritesMgr
IMPORT FGL TagEditHelper

PRIVATE TYPE TFavInputRec RECORD
   firstName STRING,
   lastName STRING,
   colors STRING,
   foods STRING
END RECORD

PRIVATE TYPE TFavDisplayRec RECORD
   firstName STRING,
   lastName STRING,
   colors STRING,
   foods STRING,
   editImage STRING,
   openImage STRING
END RECORD

PRIVATE TYPE TFavDisplayList DYNAMIC ARRAY OF TFavDisplayRec

PRIVATE DEFINE favList TFavDisplayList
PRIVATE DEFINE colorList DYNAMIC ARRAY OF STRING

PRIVATE CONSTANT cEditImage = "fa-edit"
PRIVATE CONSTANT cOpenImage = "fa-external-link"

MAIN

   CALL ProgramInit.initLogging()
   CALL ProgramInit.initUI()
   CALL ProgramInit.initApp(ProgramMgr.getAppInfo())

   OPEN WINDOW mainWindow WITH FORM "FavoritesMainForm"

   CALL uiController()

   CLOSE WINDOW mainWindow

END MAIN

PRIVATE FUNCTION uiController() RETURNS ()

   VAR list = FavoritesMgr.getFavoritesList()
   CALL convertToDisplayList(list)
   LET colorList = FavoritesMgr.getColors()

   DISPLAY ARRAY favList TO s_table.*
      ATTRIBUTES(ACCEPT=FALSE, CANCEL=FALSE)

      ON ACTION ADD
         VAR idx = inputFavorites(0)
         IF idx > 0 THEN
            CALL convertToDisplayList(getFavoritesList())
            CALL DIALOG.setCurrentRow("s_table", idx)
         END IF

      ON ACTION EDIT ATTRIBUTES(ROWBOUND)
         VAR idx = arr_curr()
         LET idx = inlineEditFavorites(idx)
         IF idx > 0 THEN
            CALL convertToDisplayList(getFavoritesList())
            CALL DIALOG.setCurrentRow("s_table", idx)
         END IF

      ON ACTION OPEN ATTRIBUTES(TEXT="Open", ROWBOUND)
         VAR idx = arr_curr()
         LET idx = inputFavorites(idx)
         IF idx > 0 THEN
            CALL convertToDisplayList(getFavoritesList())
            CALL DIALOG.setCurrentRow("s_table", idx)
         END IF

      ON ACTION DELETE
         MESSAGE "Not implemented yet"

      ON ACTION save
         IF saveFavorites() THEN
            MESSAGE "Favorites saved successfully"
         ELSE
            ERROR "Favorites failed to save!"
         END IF

      ON ACTION CLOSE
         EXIT DISPLAY

      ON ACTION EXIT
         EXIT DISPLAY

      AFTER DISPLAY
         CONTINUE DISPLAY

   END DISPLAY

END FUNCTION #uiController

PRIVATE FUNCTION inlineEditFavorites(idx INTEGER) RETURNS (INTEGER)
   DEFINE fav TFavDisplayRec
   DEFINE choices DYNAMIC ARRAY OF STRING

   IF idx == 0 THEN
      RETURN 0
   END IF

   LET int_flag = FALSE
   VAR scrIdx = scr_line()
   INPUT favList[idx].* WITHOUT DEFAULTS FROM s_table[scrIdx].*

      ON ACTION ACCEPT
         ACCEPT INPUT

      ON ACTION cancel
         LET int_flag = TRUE
         EXIT INPUT

      BEFORE FIELD colors
         CALL colorList.copyTo(choices)

      ON CHANGE colors
         VAR value = TagEditHelper.fill_proposals(DIALOG, favList[idx].colors, choices)
         IF value < 0 THEN
             ERROR "Invalid field input"
         END IF

      AFTER INPUT
         VAR success BOOLEAN
         VAR valMessage STRING
         CALL validateRec(convertFromDisplayToInputRec(favList[idx]))
            RETURNING success, valMessage
         IF NOT success THEN
            ERROR valMessage
            CONTINUE INPUT
         END IF

   END INPUT

   IF int_flag THEN
      LET int_flag = FALSE
      RETURN 0
   END IF

   CALL updateFavorite(idx, convertToRec(favList[idx]))

   RETURN idx

END FUNCTION #inputFavorites

PRIVATE FUNCTION inputFavorites(idx INTEGER) RETURNS (INTEGER)
   DEFINE fav TFavInputRec
   DEFINE choices DYNAMIC ARRAY OF STRING

   IF idx == 0 THEN
      INITIALIZE fav.* TO NULL
   ELSE
      LET fav = convertFromDisplayToInputRec(favList[idx])
   END IF

   OPEN WINDOW singleWindow WITH FORM "FavoritesSingleForm"

   LET int_flag = FALSE
   INPUT fav.* WITHOUT DEFAULTS FROM s_grid.*
      ATTRIBUTES(UNBUFFERED)

      ON ACTION ACCEPT
         ACCEPT INPUT

      ON ACTION CANCEL
         LET int_flag = TRUE
         EXIT INPUT

      BEFORE FIELD colors
         CALL colorList.copyTo(choices)

      ON CHANGE colors
         VAR value = TagEditHelper.fill_proposals(DIALOG, fav.colors, choices)
         IF value < 0 THEN
             ERROR "Invalid field input"
         END IF

      AFTER INPUT
         VAR success BOOLEAN
         VAR valMessage STRING
         CALL validateRec(fav)
            RETURNING success, valMessage
         IF NOT success THEN
            ERROR valMessage
            CONTINUE INPUT
         END IF

   END INPUT

   IF int_flag THEN
      LET int_flag = FALSE
      LET idx = 0
   ELSE
      IF idx == 0 THEN
         LET idx = addFavoriteToList(convertFromInputToRec(fav))
      ELSE
         CALL updateFavorite(idx, convertFromInputToRec(fav))
      END IF
   END IF

   CLOSE WINDOW singleWindow

   RETURN idx

END FUNCTION #inputFavorites

PRIVATE FUNCTION deleteFavorites() RETURNS (BOOLEAN)

   RETURN FALSE

END FUNCTION #deleteFavorites

PRIVATE FUNCTION validateRec(fav TFavInputRec)
   RETURNS (BOOLEAN, STRING)

   IF fav.firstName IS NULL OR fav.firstName.getLength() == 0 THEN
      RETURN FALSE, "First name is missing"
   END IF
   IF fav.lastName IS NULL OR fav.lastName.getLength() == 0 THEN
      RETURN FALSE, "Last name is missing"
   END IF

   IF fav.colors IS NULL OR fav.colors.getLength() == 0 THEN
      RETURN FALSE, "Must enter at least one color"
   END IF

   IF fav.foods IS NULL OR fav.foods.getLength() == 0 THEN
      RETURN FALSE, "Must enter at least one food"
   END IF

   RETURN TRUE, "Okay"

END FUNCTION #validateRec

PRIVATE FUNCTION convertToDisplayRec(fav TFavoriteRec) RETURNS (TFavDisplayRec)
   DEFINE displayRec TFavDisplayRec

   VAR jsonObj = util.JSONObject.fromFGL(fav)
   CALL jsonObj.toFGL(displayRec)

   LET displayRec.editImage = cEditImage
   LET displayRec.openImage = cOpenImage
   LET displayRec.colors = listToString(fav.favoriteColors)
   LET displayRec.foods = listToString(fav.favoriteFoods)

   RETURN displayRec

END FUNCTION #convertToDisplayRec

PRIVATE FUNCTION convertFromInputToDisplayRec(fav TFavInputRec) RETURNS (TFavDisplayRec)
   DEFINE displayRec TFavDisplayRec

   VAR jsonObj = util.JSONObject.fromFGL(fav)
   CALL jsonObj.toFGL(displayRec)

   LET displayRec.editImage = cEditImage
   LET displayRec.openImage = cOpenImage

   RETURN displayRec

END FUNCTION #convertFromInputToDisplayRec

PRIVATE FUNCTION convertFromDisplayToInputRec(displayRec TFavDisplayRec) RETURNS (TFavInputRec)
   DEFINE inputRec TFavInputRec

   VAR jsonObj = util.JSONObject.fromFGL(displayRec)
   CALL jsonObj.toFGL(inputRec)

   RETURN inputRec

END FUNCTION #convertFromInputToDisplayRec

PRIVATE FUNCTION convertToInputRec(fav TFavoriteRec) RETURNS (TFavInputRec)
   DEFINE inputRec TFavInputRec

   VAR jsonObj = util.JSONObject.fromFGL(fav)
   CALL jsonObj.toFGL(inputRec)

   LET inputRec.colors = listToString(fav.favoriteColors)
   LET inputRec.foods = listToString(fav.favoriteFoods)

   RETURN inputRec

END FUNCTION #convertToDisplayRec

PRIVATE FUNCTION convertToDisplayList(list TFavoriteList) RETURNS ()

   CALL favList.clear()
   VAR jsonArray = util.JSONArray.fromFGL(list)
   CALL jsonArray.toFGL(favList)
   VAR idx = 0
   FOR idx = 1 TO favList.getLength()
      LET favList[idx].editImage = cEditImage
      LET favList[idx].openImage = cOpenImage
      LET favList[idx].colors = listToString(list[idx].favoriteColors)
      LET favList[idx].foods = listToString(list[idx].favoriteFoods)
   END FOR

END FUNCTION #convertToDisplayList

PRIVATE FUNCTION convertToRec(displayRec TFavDisplayRec) RETURNS (TFavoriteRec)
   DEFINE fav TFavoriteRec

   VAR jsonObj = util.JSONObject.fromFGL(displayRec)
   CALL jsonObj.toFGL(fav)
   LET fav.favoriteColors = stringToList(displayRec.colors)
   LET fav.favoriteFoods = stringToList(displayRec.foods)

   RETURN fav

END FUNCTION #convertToRec

PRIVATE FUNCTION convertFromInputToRec(inputRec TFavInputRec) RETURNS (TFavoriteRec)
   DEFINE fav TFavoriteRec

   VAR jsonObj = util.JSONObject.fromFGL(inputRec)
   CALL jsonObj.toFGL(fav)
   LET fav.favoriteColors = stringToList(inputRec.colors)
   LET fav.favoriteFoods = stringToList(inputRec.foods)

   RETURN fav

END FUNCTION #convertFromInputToRec

PRIVATE FUNCTION convertToList() RETURNS (TFavoriteList)
   DEFINE recList TFavoriteList

   VAR jsonArray = util.JSONArray.fromFGL(favList)
   CALL jsonArray.toFGL(recList)

   RETURN recList

END FUNCTION #convertToList

PRIVATE FUNCTION stringToList(value STRING) RETURNS (DYNAMIC ARRAY OF STRING)

   VAR list = value.split(`;`)
   VAR idx = list.getLength()
   IF list[idx].getLength() == 0 THEN
      CALL list.deleteElement(idx)
   END IF
   RETURN list

END FUNCTION #stringToList

PRIVATE FUNCTION listToString(list DYNAMIC ARRAY OF STRING) RETURNS (STRING)

   VAR value = ""
   VAR idx = 0
   FOR idx = 1 TO list.getLength()
      LET value = SFMT("%1%2;", value, list[idx])
   END FOR
   RETURN value

END FUNCTION #listToString

PRIVATE FUNCTION colorCompleter(
    dlg ui.Dialog,
    currentValue STRING
) RETURNS BOOLEAN
   DEFINE completerList DYNAMIC ARRAY OF STRING

   VAR list = stringToList(currentValue)
   VAR userText = list[list.getLength()].toLowerCase()
   VAR idx = 0
   FOR idx = 1 TO colorList.getLength()
      IF colorList[idx].toLowerCase().getIndexOf(userText, 1) == 1 THEN
         VAR listIdx = completerList.getLength() + 1
         LET completerList[listIdx] = colorList[idx]
       END IF
   END FOR

   IF completerList.getLength() == 0 THEN
      RETURN FALSE
   END IF
   CALL dlg.setCompleterItems(completerList)
   RETURN TRUE

END FUNCTION