IMPORT os
IMPORT util

PUBLIC TYPE TContactRec RECORD
   firstName STRING,
   lastName STRING,
   birthDate DATE,
   emailAddress STRING,
   phoneNumber STRING
END RECORD

PUBLIC TYPE TContactList DYNAMIC ARRAY OF TContactRec

PRIVATE DEFINE _contactList TContactList
PUBLIC FUNCTION getContactList() RETURNS (TContactList)
   DEFINE contactList TContactList

   IF _contactList.getLength() > 0 THEN
      CALL _contactList.copyTo(contactList)
      RETURN contactList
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
      CALL jsonArray.toFGL(contactList)
      CALL contactList.copyTo(_contactList)
   END IF

   RETURN contactList

END FUNCTION #getContactList

PUBLIC FUNCTION addContactToList(contact TContactRec) RETURNS (INTEGER)

   VAR idx = _contactList.getLength() + 1
   LET _contactList[idx] = contact
   RETURN idx

END FUNCTION #addContactToList

PUBLIC FUNCTION updateContact(idx INTEGER, contact TContactRec) RETURNS ()

   LET _contactList[idx] = contact

END FUNCTION #updateContact

PUBLIC FUNCTION deleteContact(idx INTEGER) RETURNS ()

   IF idx > 0 AND idx <= _contactList.getLength() THEN
      CALL _contactList.deleteElement(idx)
   END IF

END FUNCTION #deleteContact

PUBLIC FUNCTION saveContacts() RETURNS (BOOLEAN)
   VAR success = TRUE

   TRY
      VAR channel = base.Channel.create()
      CALL channel.openFile(getJsonFile(), "w")
      VAR jsonArray = util.JSONArray.fromFGL(_contactList)
      VAR jsonString = util.JSON.format(jsonArray.toString())
      CALL channel.writeLine(jsonString)
      CALL channel.close()
   CATCH
      LET success = FALSE
   END TRY

   RETURN success

END FUNCTION #saveContacts

PRIVATE FUNCTION getJsonFile() RETURNS (STRING)

   VAR jsonBaseFileName = base.Application.getProgramName()
   VAR jsonFile = SFMT("..%1resource%1%2.json", os.Path.separator(), jsonBaseFileName)
   RETURN jsonFile

END FUNCTION #getJsonFile