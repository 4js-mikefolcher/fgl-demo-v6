IMPORT prometheus

--Prometheus Variables
PRIVATE CONSTANT cLogCounter = "LOG_COUNTER"
PRIVATE DEFINE loggingCounter prometheus.Counter

PRIVATE CONSTANT cFormCounter = "FORM_COUNTER"
PRIVATE DEFINE formCounter prometheus.Counter

PRIVATE CONSTANT cFormGauge = "FORM_GUAGE"
PRIVATE DEFINE formGauge prometheus.Gauge


PRIVATE DEFINE sessionMonitorFlag BOOLEAN = NULL
PRIVATE FUNCTION isMonitoring() RETURNS (BOOLEAN)

   IF sessionMonitorFlag IS NULL THEN
      LET sessionMonitorFlag = IIF(fgl_getenv("FGL_MONITORING") == "1", TRUE, FALSE)
   END IF
   RETURN sessionMonitorFlag

END FUNCTION #isMonitoring

PUBLIC FUNCTION programStart(logpath STRING) RETURNS ()

   IF NOT isMonitoring() THEN
      RETURN
   END IF

   IF loggingCounter IS NULL THEN
      LET loggingCounter = prometheus.Counter.create(
         cLogCounter,
         "Count startlog built-in function calls and program start",
         ["logfile", "program_name", "session_id"]
      )
   END IF
   CALL loggingCounter.inc(
      [logpath, base.Application.getProgramName(), getSessionId()]
   )

END FUNCTION #programStart

PUBLIC FUNCTION monitorForm(form ui.Form) RETURNS ()

   IF NOT isMonitoring() THEN
      RETURN
   END IF

   IF formCounter IS NULL THEN
      LET formCounter = prometheus.Counter.create(
         cFormCounter,
         "Count forms that are opened in a program",
         ["form_name", "session_id"]
      )
   END IF
   CALL formCounter.inc([form.getNode().getAttribute("name"), getSessionId()])

   IF formGauge IS NULL THEN
      LET formGauge = prometheus.Gauge.create(
         cFormGauge,
         "Number of forms currently open in the program",
         ["program_name", "session_id"]
      )
   END IF

   #Get a count of the current forms in the program
   VAR nodeList = ui.Interface.getRootNode().selectByTagName("Form")
   CALL formGauge.set(nodeList.getLength(), [base.Application.getProgramName(), getSessionId()])

END FUNCTION #monitorForm

PUBLIC FUNCTION programEnd() RETURNS ()

   IF NOT isMonitoring() THEN
      RETURN
   END IF

   #TODO: Add monitoring...

END FUNCTION #programStart

PRIVATE DEFINE currentSessionId STRING
PRIVATE FUNCTION getSessionId() RETURNS (STRING)

   IF currentSessionId IS NULL THEN
      LET currentSessionId = fgl_getenv("FGL_VMPROXY_SESSION_ID")
   END IF
   RETURN NVL(currentSessionId, "none")

END FUNCTION #getSessionId