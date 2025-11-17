IMPORT os

IMPORT FGL ProgramInit
IMPORT FGL ProgramMgr

MAIN

   CALL ProgramInit.initLogging()
   CALL ProgramInit.initUI()
   CALL ProgramInit.initApp(ProgramMgr.getAppInfo())


   CALL ui.Interface.loadStartMenu(SFMT("..%1resource%1MainContainer.4sm", os.Path.separator()))

   OPEN WINDOW mainWindow WITH FORM "MainForm"

   CALL uiController()

   CLOSE WINDOW mainWindow

END MAIN

PRIVATE FUNCTION uiController() RETURNS ()
   DEFINE programList ProgramMgr.TProgramList

   LET programList = ProgramMgr.getProgramList()
   DISPLAY ARRAY programList TO s_table.*
      ATTRIBUTES(ACCEPT=FALSE, CANCEL=FALSE)

      BEFORE ROW
         VAR idx = arr_curr()
         CALL displayProgram(programList[idx])

      ON ACTION ADD
         MESSAGE "Not implemented yet"

      ON ACTION EDIT
         MESSAGE "Not implemented yet"

      ON ACTION DELETE
         MESSAGE "Not implemented yet"

      ON ACTION EXIT
         EXIT DISPLAY

      ON ACTION CLOSE
         EXIT DISPLAY

      ON ACTION run_pgm
         VAR idx = arr_curr()
         CALL runProgram(programList[idx])

      AFTER DISPLAY
         CONTINUE DISPLAY

   END DISPLAY

END FUNCTION #uiController

PRIVATE FUNCTION displayProgram(programRec TProgramRec) RETURNS ()

   DISPLAY programRec.programName TO s_grid.programName
   DISPLAY programRec.programDesc TO s_grid.programDesc
   DISPLAY programRec.fglExecutable TO s_grid.fglExecutable
   DISPLAY programRec.programArgs TO s_grid.programArgs
   DISPLAY programRec.runWithoutWaiting TO s_grid.runWithoutWaiting
   DISPLAY programRec.programIcon TO s_grid.programIcon
   DISPLAY programRec.programIcon TO s_grid.icon

END FUNCTION #displayProgram

PRIVATE FUNCTION runProgram(programRec TProgramRec) RETURNS ()

   VAR runCommand = "fglrun %1 %2"
   #DISPLAY SFMT(runCommand, programRec.fglExecutable, programRec.programArgs)
   IF programRec.runWithoutWaiting == "Yes" THEN
      RUN SFMT(runCommand, programRec.fglExecutable, programRec.programArgs) WITHOUT WAITING
   ELSE
      RUN SFMT(runCommand, programRec.fglExecutable, programRec.programArgs)
   END IF

END FUNCTION #runProgram