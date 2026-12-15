resource "aidial_model" "azure_gpt_4o_mini_transcribe" {
  bucket          = "platform"
  path            = "azure.gpt-4o-mini-transcribe"
  type            = "TRANSCRIPTION"
  display_name    = "GPT-4o mini Transcribe"
  display_version = "2025-03-20"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2026-10-15"
  updated_at      = 1717200000000
  icon_url        = "gpt3.svg"
  description     = "GPT-4o mini Transcribe is a speech-to-text model that uses GPT-4o mini to transcribe audio. It offers improvements to word error rate and better language recognition and accuracy compared to original Whisper models. Use it for more accurate transcripts."
  description_keywords = [
    "Speech Transcription",
  ]
  input_attachment_types = [
    "audio/*",
  ]
  features = {
    tools_supported = false
  }
  limits = {
    max_total_tokens = 16000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000003"
    }
    completion = {
      rate = "0.000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-4o-mini-transcribe"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
