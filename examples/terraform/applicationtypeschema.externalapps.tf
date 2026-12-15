resource "aidial_application_type_schema" "externalapps" {
  bucket = "platform"
  path   = "externalapps"
  schema = jsonencode({
    "$schema"                                = "https://dial.epam.com/application_type_schemas/schema#"
    "$id"                                    = "https://mydial.epam.com/custom_application_schemas/externalapps"
    "dial:applicationTypeDisplayName"        = "External App"
    "dial:applicationTypeCompletionEndpoint" = "https://mydial.epam.com/custom_application_schemas/externalapps"
    "$defs"                                  = {}
    properties = {
      external_url = {
        title  = "External URL"
        type   = "string"
        format = "uri"
        "dial:meta" = {
          "dial:propertyKind"  = "client"
          "dial:propertyOrder" = 1
        }
      }
    }
    required = [
      "external_url",
    ]
  })
}
