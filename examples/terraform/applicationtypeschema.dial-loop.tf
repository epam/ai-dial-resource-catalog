resource "aidial_application_type_schema" "dial_loop" {
  bucket = "platform"
  path   = "dial-loop"
  schema = jsonencode({
    "$schema"                                   = "https://dial.epam.com/application_type_schemas/schema#"
    "$id"                                       = "https://mydial.epam.com/custom_application_schemas/dial-loop"
    description                                 = "A DIAL Loop project: an agentic run executed in an isolated DIAL Loop sandbox"
    "dial:applicationTypeDisplayName"           = "DIAL Loop"
    "dial:applicationTypeEditorUrl"             = "http://dial-loop-editor/dial/editor"
    "dial:applicationTypeCompletionEndpoint"    = "http://dial-loop-runner/openai/deployments/dial-loop/chat/completions"
    "dial:applicationTypeConfigurationEndpoint" = "http://dial-loop-runner/openai/deployments/dial-loop/configuration"
    "dial:applicationTypeSchemaEndpoint"        = "http://dial-loop-runner/dial/application-schema"
    "dial:applicationTypeMcp" = {
      "dial:endpoint"  = "http://dial-loop-runner/mcp"
      "dial:transport" = "HTTP"
      "dial:allowedTools" = [
        "get_project",
        "list_sessions",
        "list_runs",
        "run",
        "get_run",
        "list_artifacts",
        "download_artifact",
        "cancel_run",
        "update_project",
      ]
      "dial:mcpConfigDelivery"    = "header"
      "dial:forwardPerRequestKey" = true
    }
  })
}
