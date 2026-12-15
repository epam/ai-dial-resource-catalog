resource "aidial_model" "azure_whisper" {
  bucket          = "platform"
  path            = "azure.whisper"
  type            = "TRANSCRIPTION"
  display_name    = "whisper"
  display_version = "001"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-02-26"
  icon_url        = "gpt3.svg"
  description     = "Whisper is a general-purpose speech recognition model, trained on a large dataset of diverse audio. You can also use it as a multitask model to perform multilingual speech recognition as well as speech translation and language identification."
  description_keywords = [
    "Speech Transcription",
  ]
  input_attachment_types = [
    "audio/*",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = true
  }
  limits = {
    max_total_tokens = 300000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0001"
    }
    completion = {
      rate = "0"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "whisper"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
