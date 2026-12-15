resource "aidial_model" "azure_gpt_audio" {
  bucket          = "platform"
  path            = "azure.gpt-audio"
  type            = "CHAT"
  display_name    = "GPT Audio"
  display_version = "2025-08-28"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-03-02"
  updated_at      = 1696118400000
  icon_url        = "gpt3.svg"
  description     = "gpt-audio enables voice-based interaction by processing spoken prompts and generating responses, capturing subtle audio cues for deeper, more immersive experiences."
  description_keywords = [
    "Transcribe",
    "Text-to-Speech",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = true
  }
  defaults = {
    modalities = [
      "text",
      "audio",
    ]
    audio = {
      voice  = "alloy"
      format = "pcm16"
    }
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000025"
    }
    completion = {
      rate = "0.00001"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-audio"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
