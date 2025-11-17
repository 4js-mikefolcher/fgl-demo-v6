IMPORT util

IMPORT FGL ProgramInit
IMPORT FGL ProgramMgr
IMPORT FGL PhoneMgr

PRIVATE TYPE TContactDisplayRec RECORD
   firstName STRING,
   lastName STRING,
   birthDate DATE,
   emailAddress STRING,
   phoneNumber STRING,
   editImage STRING,
   openImage STRING
END RECORD

PRIVATE TYPE TContactDisplayList DYNAMIC ARRAY OF TContactDisplayRec

PRIVATE DEFINE contactList TContactDisplayList

PRIVATE CONSTANT cEditImage = "fa-edit"
PRIVATE CONSTANT cOpenImage = "fa-external-link"

MAIN

   CALL ProgramInit.initLogging()
   CALL ProgramInit.initUI()
   CALL ProgramInit.initApp(ProgramMgr.getAppInfo())

   OPEN WINDOW mainWindow WITH FORM "PhoneDemoForm"

   CALL uiController()

   CLOSE WINDOW mainWindow

END MAIN

PRIVATE FUNCTION uiController() RETURNS ()

   VAR list = PhoneMgr.getContactList()
   CALL convertToDisplayList(list)
   DISPLAY ARRAY contactList TO s_table.*
      ATTRIBUTES(ACCEPT=FALSE)

      ON ACTION ADD
         VAR idx = inputContact(0)
         IF idx > 0 THEN
            CALL convertToDisplayList(getContactList())
            CALL DIALOG.setCurrentRow("s_table", idx)
         END IF

      ON ACTION EDIT ATTRIBUTES(ROWBOUND)
         VAR idx = arr_curr()
         LET idx = inlineEditContact(idx)
         IF idx > 0 THEN
            CALL convertToDisplayList(getContactList())
            CALL DIALOG.setCurrentRow("s_table", idx)
         END IF

      ON ACTION OPEN ATTRIBUTES(TEXT="Open", ROWBOUND)
         VAR idx = arr_curr()
         LET idx = inputContact(idx)
         IF idx > 0 THEN
            CALL convertToDisplayList(getContactList())
            CALL DIALOG.setCurrentRow("s_table", idx)
         END IF

      ON ACTION DELETE
         MESSAGE "Not implemented yet"

      ON ACTION save
         IF saveContacts() THEN
            MESSAGE "Contacts saved successfully"
         ELSE
            ERROR "Contacts failed to save!"
         END IF

      ON ACTION CANCEL
         EXIT DISPLAY

      ON ACTION EXIT
         EXIT DISPLAY

      AFTER DISPLAY
         CONTINUE DISPLAY

   END DISPLAY

END FUNCTION #uiController

PRIVATE FUNCTION inlineEditContact(idx INTEGER) RETURNS (INTEGER)
   DEFINE contact TContactDisplayRec

   IF idx == 0 THEN
      RETURN 0
   END IF

   LET int_flag = FALSE
   VAR scrIdx = scr_line()
   INPUT contactList[idx].* WITHOUT DEFAULTS FROM s_table[scrIdx].*

      ON ACTION ACCEPT
         ACCEPT INPUT

      ON ACTION cancel
         LET int_flag = TRUE
         EXIT INPUT

      AFTER INPUT
         VAR success BOOLEAN
         VAR valMessage STRING
         CALL validateRec(convertToRec(contactList[idx]))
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

   CALL updateContact(idx, convertToRec(contact))

   RETURN idx

END FUNCTION #inputContact

PRIVATE FUNCTION inputContact(idx INTEGER) RETURNS (INTEGER)
   DEFINE contact TContactRec

   IF idx == 0 THEN
      INITIALIZE contact.* TO NULL
   ELSE
      LET contact = convertToRec(contactList[idx])
   END IF

   OPEN WINDOW singleWindow WITH FORM "PhoneSingleForm"

   LET int_flag = FALSE
   INPUT contact.* WITHOUT DEFAULTS FROM s_grid.*

      ON ACTION ACCEPT
         ACCEPT INPUT

      ON ACTION CANCEL
         LET int_flag = TRUE
         EXIT INPUT

      AFTER INPUT
         VAR success BOOLEAN
         VAR valMessage STRING
         CALL validateRec(contact)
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
         LET idx = addContactToList(contact)
      ELSE
         CALL updateContact(idx, contact)
      END IF
   END IF

   CLOSE WINDOW singleWindow

   RETURN idx

END FUNCTION #inputContact

PRIVATE FUNCTION deleteContact() RETURNS (BOOLEAN)

   RETURN FALSE

END FUNCTION #deleteContact

PRIVATE FUNCTION displayContact(contactRec TContactRec) RETURNS ()

   DISPLAY contactRec.* TO s_grid.*

END FUNCTION #displayContact

PRIVATE FUNCTION validateRec(contact TContactRec)
   RETURNS (BOOLEAN, STRING)

   IF contact.firstName IS NULL OR contact.firstName.getLength() == 0 THEN
      RETURN FALSE, "First name is missing"
   END IF
   IF contact.lastName IS NULL OR contact.lastName.getLength() == 0 THEN
      RETURN FALSE, "Last name is missing"
   END IF

   IF contact.birthDate IS NULL THEN
      RETURN FALSE, "Birth Date is missing"
   END IF

   RETURN TRUE, "Okay"

END FUNCTION #validateRec

PRIVATE FUNCTION convertToDisplayRec(contact TContactRec) RETURNS (TContactDisplayRec)
   DEFINE displayRec TContactDisplayRec

   VAR jsonObj = util.JSONObject.fromFGL(contact)
   CALL jsonObj.toFGL(displayRec)

   LET displayRec.editImage = cEditImage
   LET displayRec.openImage = cOpenImage

   RETURN displayRec

END FUNCTION #convertToDisplayRec

PRIVATE FUNCTION convertToDisplayList(list TContactList) RETURNS ()

   CALL contactList.clear()
   VAR jsonArray = util.JSONArray.fromFGL(list)
   CALL jsonArray.toFGL(contactList)
   VAR idx = 0
   FOR idx = 1 TO contactList.getLength()
      LET contactList[idx].editImage = cEditImage
      LET contactList[idx].openImage = cOpenImage
   END FOR

END FUNCTION #convertToDisplayList

PRIVATE FUNCTION convertToRec(displayRec TContactDisplayRec) RETURNS (TContactRec)
   DEFINE contact TContactRec

   VAR jsonObj = util.JSONObject.fromFGL(displayRec)
   CALL jsonObj.toFGL(contact)

   RETURN contact

END FUNCTION #convertToRec

PRIVATE FUNCTION convertToList() RETURNS (TContactList)
   DEFINE recList TContactList

   VAR jsonArray = util.JSONArray.fromFGL(contactList)
   CALL jsonArray.toFGL(recList)

   RETURN recList

END FUNCTION #convertToList