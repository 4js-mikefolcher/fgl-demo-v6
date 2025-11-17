IMPORT os

IMPORT FGL AppTypes
IMPORT FGL Monitoring

PRIVATE CONSTANT cLoggingDir = "log"
PRIVATE CONSTANT cResourceDir = "resource"
PRIVATE CONSTANT cActionDefaultFileName = "Demov6.4ad"
PRIVATE CONSTANT cStyleFileName = "Demov6.4st"

PUBLIC FUNCTION initLogging() RETURNS ()

   CALL startlog(getLogPath())
   CALL Monitoring.programStart(getLogPath())

END FUNCTION

PUBLIC FUNCTION initUI() RETURNS ()

   OPTIONS INPUT WRAP
   OPTIONS ON CLOSE APPLICATION CALL applicationClose
   CALL ui.Interface.loadActionDefaults(getActionDefaultPath())
   CALL ui.Interface.loadStyles(getStylePath())
   CALL ui.Form.setDefaultInitializerFunction(FUNCTION initForm)

END FUNCTION #initUI

PUBLIC FUNCTION initForm(form ui.Form) RETURNS ()

   #TODO: Add form initialization logic
   CALL Monitoring.monitorForm(form)

END FUNCTION #initForm

PUBLIC FUNCTION initApp(appInfo TAppInfoRec) RETURNS ()

   CALL ui.Interface.setName(appInfo.appName)
   CALL ui.Interface.setImage(appInfo.appIcon)

END FUNCTION #initApp

PUBLIC FUNCTION applicationClose() RETURNS ()

   CALL Monitoring.programEnd()

END FUNCTION #applicationClose

PRIVATE DEFINE logPath STRING
PUBLIC FUNCTION getLogPath() RETURNS (STRING)

   IF logPath IS NULL THEN
      VAR pgmName = base.Application.getProgramName()
      LET logPath = SFMT(
         "..%1%2%1%3.log",
         os.Path.separator(),
         cLoggingDir,
         pgmName
      )
   END IF
   RETURN logPath

END FUNCTION #getLogDir

PRIVATE DEFINE actionDefaultPath STRING
PRIVATE FUNCTION getActionDefaultPath() RETURNS (STRING)

   IF actionDefaultPath IS NULL THEN
      LET actionDefaultPath = SFMT(
         "..%1%2%1%3",
         os.Path.separator(),
         cResourceDir,
         cActionDefaultFileName
      )
   END IF
   RETURN actionDefaultPath

END FUNCTION #actionDefaultPath

PRIVATE DEFINE stylePath STRING
PRIVATE FUNCTION getStylePath() RETURNS (STRING)

   IF stylePath IS NULL THEN
      LET stylePath = SFMT(
         "..%1%2%1%3",
         os.Path.separator(),
         cResourceDir,
         cStyleFileName
      )
   END IF
   RETURN stylePath

END FUNCTION #getStylePath