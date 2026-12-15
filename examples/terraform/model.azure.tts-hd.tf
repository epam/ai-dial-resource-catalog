resource "aidial_model" "azure_tts_hd" {
  bucket          = "platform"
  path            = "azure.tts-hd"
  type            = "CHAT"
  display_name    = "tts-hd"
  display_version = "001"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-01-20"
  icon_url        = "gpt3.svg"
  description     = "TTS-HD is a model that converts text to natural sounding speech."
  description_keywords = [
    "Text-to-Speech",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = true
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000033"
    }
    completion = {
      rate = "0"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "tts-hd"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
