resource "aidial_model" "azure_gpt_4o_transcribe_diarize" {
  bucket          = "platform"
  path            = "azure.gpt-4o-transcribe-diarize"
  type            = "TRANSCRIPTION"
  display_name    = "GPT-4o Transcribe Diarize"
  display_version = "2025-10-15"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-04-15"
  updated_at      = 1717200000000
  icon_url        = "gpt3.svg"
  description     = "<span style='color:red'>Supported only .mp3 files!</span> The gpt-4o-transcribe-diarize model is a cutting-edge speech-to-text solution that leverages the advanced capabilities of GPT-4o to deliver highly accurate audio transcriptions. This model offers significant improvements in word error rate and language recognition, and now equipped with diarization support aka identifying different speakers through the transcription. Designed for precision and efficiency, gpt-4o-transcribe-diarize aims to provide users with reliable and accurate transcripts, making it a valuable tool for various applications."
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
      rate = "0.0000025"
    }
    completion = {
      rate = "0.00001"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-4o-transcribe-diarize"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
