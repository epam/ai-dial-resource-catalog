resource "aidial_model" "azure_gpt_4o_transcribe" {
  bucket          = "platform"
  path            = "azure.gpt-4o-transcribe"
  type            = "TRANSCRIPTION"
  display_name    = "GPT-4o Transcribe"
  display_version = "2025-03-20"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2026-10-15"
  updated_at      = 1717200000000
  icon_url        = "gpt3.svg"
  description     = "GPT-4o Transcribe is a speech-to-text model that uses GPT-4o to transcribe audio. It offers improvements to word error rate and better language recognition and accuracy compared to original Whisper models. Use it for more accurate transcripts."
  description_keywords = [
    "Speech Transcription",
  ]
  input_attachment_types = [
    "audio/mpeg",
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
      rate = "0.000006"
    }
    completion = {
      rate = "0.00001"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-4o-transcribe"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
