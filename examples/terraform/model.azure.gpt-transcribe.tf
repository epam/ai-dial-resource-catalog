resource "aidial_model" "azure_gpt_transcribe" {
  bucket          = "platform"
  path            = "azure.gpt-transcribe"
  type            = "TRANSCRIPTION"
  display_name    = "GPT Transcribe"
  display_version = "2026-07-28"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2028-02-01"
  icon_url        = "gpt3.svg"
  description     = "GPT Transcribe is OpenAI's high-accuracy speech-to-text model for file and realtime input transcription. In Azure it is an offline transcription model for audio files, with language hints."
  description_keywords = [
    "Speech Transcription",
  ]
  input_attachment_types = [
    "audio/*",
  ]
  features = {
    tools_supported = false
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000075"
    }
    completion = {
      rate = "0"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-transcribe"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
