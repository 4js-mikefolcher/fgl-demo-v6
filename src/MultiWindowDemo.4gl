IMPORT FGL ProgramInit
IMPORT FGL ProgramMgr

MAIN

   CALL ProgramInit.initLogging()
   CALL ProgramInit.initUI()
   CALL ProgramInit.initApp(ProgramMgr.getAppInfo())

   CALL uiController(1, "main2")

END MAIN

PRIVATE FUNCTION uiController(windowCount INTEGER, windowStyle STRING) RETURNS ()

   VAR nextWindowStyle = "dialog"
   CALL openWindow(windowCount, windowStyle)

   WHILE int_flag == FALSE

      INPUT nextWindowStyle WITHOUT DEFAULTS FROM formonly.formStyle
         ATTRIBUTES(UNBUFFERED, ACCEPT=FALSE)

         BEFORE INPUT
            VAR currentForm = ui.Window.getCurrent().getForm()
            DISPLAY currentForm.getNode().toString() TO formonly.formXML
            DISPLAY windowCount TO formonly.formCount
            IF windowCount >= 10 THEN
               CALL dialog.setActionActive("open", FALSE)
            END IF

         ON ACTION CANCEL
            LET int_flag = TRUE
            EXIT INPUT

         ON ACTION OPEN
            ACCEPT INPUT

      END INPUT
      IF int_flag == FALSE THEN
         CALL uiController((windowCount + 1), nextWindowStyle)
         LET int_flag = FALSE
      END IF
   END WHILE

   CALL closeWindow(windowCount)

END FUNCTION #uiController

PRIVATE FUNCTION openWindow(windowCount INTEGER, windowStyle STRING) RETURNS ()

   VAR windowTitle = SFMT("Window Count %1", windowCount)

   CASE windowCount
      WHEN 1
         OPEN WINDOW window1 WITH FORM "MultiWindowForm"
            ATTRIBUTES(TEXT=windowTitle, STYLE=windowStyle)
      WHEN 2
         OPEN WINDOW window2 WITH FORM "MultiWindowForm"
            ATTRIBUTES(TEXT=windowTitle, STYLE=windowStyle)
      WHEN 3
         OPEN WINDOW window3 WITH FORM "MultiWindowForm"
            ATTRIBUTES(TEXT=windowTitle, STYLE=windowStyle)
      WHEN 4
         OPEN WINDOW window4 WITH FORM "MultiWindowForm"
            ATTRIBUTES(TEXT=windowTitle, STYLE=windowStyle)
      WHEN 5
         OPEN WINDOW window5 WITH FORM "MultiWindowForm"
            ATTRIBUTES(TEXT=windowTitle, STYLE=windowStyle)
      WHEN 6
         OPEN WINDOW window6 WITH FORM "MultiWindowForm"
            ATTRIBUTES(TEXT=windowTitle, STYLE=windowStyle)
      WHEN 7
         OPEN WINDOW window7 WITH FORM "MultiWindowForm"
            ATTRIBUTES(TEXT=windowTitle, STYLE=windowStyle)
      WHEN 8
         OPEN WINDOW window8 WITH FORM "MultiWindowForm"
            ATTRIBUTES(TEXT=windowTitle, STYLE=windowStyle)
      WHEN 9
         OPEN WINDOW window9 WITH FORM "MultiWindowForm"
            ATTRIBUTES(TEXT=windowTitle, STYLE=windowStyle)
      WHEN 10
         OPEN WINDOW window10 WITH FORM "MultiWindowForm"
            ATTRIBUTES(TEXT=windowTitle, STYLE=windowStyle)
   END CASE

END FUNCTION

PRIVATE FUNCTION closeWindow(windowCount INTEGER) RETURNS ()


   CASE windowCount
      WHEN 1
         CLOSE WINDOW window1
      WHEN 2
         CLOSE WINDOW window2
      WHEN 3
         CLOSE WINDOW window3
      WHEN 4
         CLOSE WINDOW window4
      WHEN 5
         CLOSE WINDOW window5
      WHEN 6
         CLOSE WINDOW window6
      WHEN 7
         CLOSE WINDOW window7
      WHEN 8
         CLOSE WINDOW window8
      WHEN 9
         CLOSE WINDOW window9
      WHEN 10
         CLOSE WINDOW window10
   END CASE

END FUNCTION

