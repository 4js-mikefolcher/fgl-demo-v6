IMPORT FGL AppTypes

PUBLIC TYPE TProgramRec RECORD
   programName STRING,
   programDesc STRING,
   fglExecutable STRING ATTRIBUTE(JSONPattern =`^\w+\.42[rm]$`),
   programArgs STRING,
   runWithoutWaiting STRING ATTRIBUTE (JSONEnum='"Yes"|"No"'),
   programIcon STRING
END RECORD

PUBLIC TYPE TProgramList DYNAMIC ARRAY OF TProgramRec

PRIVATE DEFINE programList TProgramList
PUBLIC FUNCTION getProgramList() RETURNS (TProgramList)

   IF programList.getLength() == 0 THEN

      #TODO: Load from a file in the future
      VAR idx = 1
      LET programList[idx].programName = "Container Demo"
      LET programList[idx].programDesc = "The program demonstrates the container demo and acts as the parent container for all the child programs"
      LET programList[idx].fglExecutable = "MainContainer.42m"
      LET programList[idx].programArgs = NULL
      LET programList[idx].runWithoutWaiting = "Yes"
      LET programList[idx].programIcon = "fa-cubes"

      LET idx += 1
      LET programList[idx].programName = "Phone Number Demo"
      LET programList[idx].programDesc = "The program demonstrates the Phone Number Widget and how it works from a user perspective"
      LET programList[idx].fglExecutable = "PhoneDemo.42m"
      LET programList[idx].programArgs = NULL
      LET programList[idx].runWithoutWaiting = "Yes"
      LET programList[idx].programIcon = "fa-phone-square"

      LET idx += 1
      LET programList[idx].programName = "Tag Edit Demo"
      LET programList[idx].programDesc = "The program demonstrates the Tag Edit Widget and how it works from a user perspective"
      LET programList[idx].fglExecutable = "FavoritesDemo.42m"
      LET programList[idx].programArgs = NULL
      LET programList[idx].runWithoutWaiting = "Yes"
      LET programList[idx].programIcon = "fa-heart"

      LET idx += 1
      LET programList[idx].programName = "Excel Demo"
      LET programList[idx].programDesc = "The program demonstrates the multiple column sorting and how it works from a user perspective"
      LET programList[idx].fglExecutable = "ExcelDemo.42m"
      LET programList[idx].programArgs = NULL
      LET programList[idx].runWithoutWaiting = "Yes"
      LET programList[idx].programIcon = "fa-file-excel-o"

      LET idx += 1
      LET programList[idx].programName = "Multi-Window Demo"
      LET programList[idx].programDesc = "The program demonstrates the opening of multiple windows to experience the v6 behavior of both traditional and model windows."
      LET programList[idx].fglExecutable = "MultiWindowDemo.42m"
      LET programList[idx].programArgs = NULL
      LET programList[idx].runWithoutWaiting = "Yes"
      LET programList[idx].programIcon = "fa-clone"

   END IF

   RETURN programList

END FUNCTION #getProgramList

PUBLIC FUNCTION getAppInfo() RETURNS (TAppInfoRec)
   DEFINE appInfo TAppInfoRec

   VAR programName = base.Application.getProgramName()
   VAR pgmList = getProgramList()
   VAR idx = 0
   FOR idx = 1 TO pgmList.getLength()
      IF pgmList[idx].fglExecutable.getIndexOf(programName, 1) > 0 THEN
         LET appInfo.appName = pgmList[idx].programName
         LET appInfo.appIcon = pgmList[idx].programIcon
         EXIT FOR
      END IF
   END FOR
   RETURN appInfo

END FUNCTION #getAppInfo

