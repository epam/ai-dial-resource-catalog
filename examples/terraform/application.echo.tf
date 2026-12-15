resource "aidial_application" "echo" {
  bucket             = "platform"
  path               = "echo"
  endpoint           = "http://dial-echo/openai/deployments/echo/chat/completions"
  display_name       = "echo"
  icon_url           = "Echo.svg"
  description        = "This demo application simply repeats back user's input."
  forward_auth_token = false
  features = {
    rateEndpoint                           = "http://dial-echo/openai/deployments/echo/rate"
    systemPromptSupported                  = true
    toolsSupported                         = false
    seedSupported                          = false
    urlAttachmentsSupported                = true
    folderAttachmentsSupported             = true
    allowResume                            = true
    accessibleByPerRequestKey              = true
    contentPartsSupported                  = false
    temperatureSupported                   = true
    parallelToolCallsSupported             = true
    assistantAttachmentsInRequestSupported = false
    maxTokensSupported                     = true
    customTemperatureSupported             = true
    skillsSupported                        = false
  }
  input_attachment_types = [
    "*/*",
  ]
  defaults     = {}
  interceptors = []
  description_keywords = [
    "Text Generation",
  ]
  max_retry_attempts = 1
  dependencies       = []
  application_properties = {
    application_properties = {}
  }
}
