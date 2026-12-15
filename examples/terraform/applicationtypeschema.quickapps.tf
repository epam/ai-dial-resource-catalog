resource "aidial_application_type_schema" "quickapps" {
  bucket = "platform"
  path   = "quickapps"
  schema = jsonencode({
    "$schema"                                                    = "https://dial.epam.com/application_type_schemas/schema#"
    "$id"                                                        = "https://mydial.epam.com/custom_application_schemas/quickapps"
    "dial:applicationTypeDisplayName"                            = "Quick App"
    "dial:appendApplicationPropertiesHeader"                     = false
    "dial:applicationTypeAssistantAttachmentsInRequestSupported" = true
    "dial:applicationTypeEditorUrl"                              = "https://quickapp.dialx.ai"
    "dial:applicationTypeCompletionEndpoint"                     = "http://quickapps-backend/openai/deployments/quick_apps2/chat/completions"
    "dial:applicationTypeConfigurationEndpoint"                  = "http://quickapps-backend/openai/deployments/quick_apps2/configuration"
    "dial:applicationTypeSchemaEndpoint"                         = "http://quickapps-backend/v1/configuration-support/application-schema"
    "dial:applicationTypeRoutes" = {
      configuration_support_read = {
        "dial:paths" = [
          "/v1/configuration-support(/[^/]+)*$",
        ]
        "dial:methods" = [
          "GET",
        ]
        "dial:rewritePath" = true
        "dial:permissions" = [
          "WRITE",
        ]
        "dial:upstreams" = [
          {
            "dial:endpoint" = "http://quickapps-backend"
          },
        ]
      }
      configuration_support_skill_validate = {
        "dial:paths" = [
          "/v1/configuration-support/skills/validate$",
        ]
        "dial:methods" = [
          "POST",
        ]
        "dial:rewritePath" = true
        "dial:permissions" = [
          "WRITE",
        ]
        "dial:upstreams" = [
          {
            "dial:endpoint" = "http://quickapps-backend"
          },
        ]
        "dial:attachmentPaths" = {
          "dial:requestBody" = [
            "@.url",
          ]
        }
      }
    }
  })
}
