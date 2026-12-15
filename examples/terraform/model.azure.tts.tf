resource "aidial_model" "azure_tts" {
  bucket          = "platform"
  path            = "azure.tts"
  type            = "CHAT"
  display_name    = "tts"
  display_version = "001"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-01-20"
  icon_url        = "gpt3.svg"
  description     = "TTS is a model that converts text to natural sounding speech. TTS is optimized for realtime or interactive scenarios. For offline scenarios, TTS-HD provides higher quality. The API supports six different voices."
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
      rate = "0.000015"
    }
    completion = {
      rate = "0"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "tts"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
