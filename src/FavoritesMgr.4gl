IMPORT os
IMPORT util

PUBLIC TYPE TFavoriteRec RECORD
   firstName STRING,
   lastName STRING,
   favoriteColors DYNAMIC ARRAY OF STRING,
   favoriteFoods DYNAMIC ARRAY OF STRING
END RECORD

PUBLIC TYPE TFavoriteList DYNAMIC ARRAY OF TFavoriteRec

PRIVATE DEFINE _favList TFavoriteList
PUBLIC FUNCTION getFavoritesList() RETURNS (TFavoriteList)
   DEFINE favList TFavoriteList

   IF _favList.getLength() > 0 THEN
      CALL _favList.copyTo(favList)
      RETURN favList
   END IF

   VAR jsonFile = getJsonFile()

   IF os.Path.exists(jsonFile) THEN
      VAR channel = base.Channel.create()
      VAR jsonString = ""
      VAR jsonLine = ""
      CALL channel.openFile(jsonFile, "r")
      WHILE TRUE
         LET jsonLine = channel.readLine()
         IF channel.isEof() THEN
            EXIT WHILE
         END IF
         LET jsonString = jsonString.append(jsonLine)
      END WHILE
      CALL channel.close()
      VAR jsonArray = util.JSONArray.parse(jsonString)
      CALL jsonArray.toFGL(favList)
      CALL favList.copyTo(_favList)
   END IF

   RETURN favList

END FUNCTION #getFavoritesList

PUBLIC FUNCTION addFavoriteToList(fav TFavoriteRec) RETURNS (INTEGER)

   VAR idx = _favList.getLength() + 1
   LET _favList[idx] = fav
   RETURN idx

END FUNCTION #addFavoriteToList

PUBLIC FUNCTION updateFavorite(idx INTEGER, fav TFavoriteRec) RETURNS ()

   LET _favList[idx] = fav

END FUNCTION #updateFavorite

PUBLIC FUNCTION deleteFavorite(idx INTEGER) RETURNS ()

   IF idx > 0 AND idx <= _favList.getLength() THEN
      CALL _favList.deleteElement(idx)
   END IF

END FUNCTION #deleteFavorite

PUBLIC FUNCTION saveFavorites() RETURNS (BOOLEAN)
   VAR success = TRUE

   TRY
      VAR channel = base.Channel.create()
      CALL channel.openFile(getJsonFile(), "w")
      VAR jsonArray = util.JSONArray.fromFGL(_favList)
      VAR jsonString = util.JSON.format(jsonArray.toString())
      CALL channel.writeLine(jsonString)
      CALL channel.close()
   CATCH
      LET success = FALSE
   END TRY

   RETURN success

END FUNCTION #saveFavorites

PUBLIC FUNCTION getColors() RETURNS (DYNAMIC ARRAY OF STRING)
   DEFINE colors DICTIONARY OF STRING

   VAR peopleIdx = 0
   FOR peopleIdx = 1 TO _favList.getLength()

      VAR colorIdx = 0
      FOR colorIdx = 1 TO _favList[peopleIdx].favoriteColors.getLength()
         VAR color = _favList[peopleIdx].favoriteColors[colorIdx]
         LET colors[color] = color
      END FOR

   END FOR

   VAR colorList = colors.getKeys()
   CALL colorList.sort("", FALSE)
   RETURN colorList

END FUNCTION #getColors

PRIVATE FUNCTION getJsonFile() RETURNS (STRING)

   VAR jsonBaseFileName = base.Application.getProgramName()
   VAR jsonFile = SFMT("..%1resource%1%2.json", os.Path.separator(), jsonBaseFileName)
   RETURN jsonFile

END FUNCTION #getJsonFile