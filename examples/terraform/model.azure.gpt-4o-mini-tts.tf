resource "aidial_model" "azure_gpt_4o_mini_tts" {
  bucket          = "platform"
  path            = "azure.gpt-4o-mini-tts"
  type            = "CHAT"
  display_name    = "GPT-4o mini TTS"
  display_version = "2025-03-20"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2026-10-15"
  icon_url        = "gpt3.svg"
  description     = "GPT-4o mini TTS is a text-to-speech model built on GPT-4o mini, a fast and powerful language model. Use it to convert text to natural sounding spoken text. The maximum number of input tokens is 2000."
  description_keywords = [
    "Speech Generation",
  ]
  features = {
    tools_supported = false
  }
  limits = {
    max_total_tokens = 300000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000006"
    }
    completion = {
      rate = "0.000012"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-4o-mini-tts"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
