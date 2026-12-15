resource "aidial_model" "azure_gpt_5_nano" {
  bucket          = "platform"
  path            = "azure.gpt-5-nano"
  type            = "CHAT"
  display_name    = "GPT-5 nano"
  display_version = "2025-08-07"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-02-09"
  updated_at      = 1717113600000
  icon_url        = "gpt3.svg"
  description     = "GPT-5 nano is a new class of reasoning model which focuses on ultra-low-latency and speed with rich Q&A capabilities."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
  ]
  input_attachment_types = [
    "image/*",
    "text/plain",
    "text/markdown",
    "application/pdf",
  ]
  features = {
    auto_caching_supported = true
    temperature_supported  = false
    tools_supported        = true
  }
  limits = {
    max_total_tokens      = 272000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000005"
    }
    completion = {
      rate = "0.0000004"
    }
    cache_read = {
      rate = "0.000000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5-nano"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
    openaiResponses = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
