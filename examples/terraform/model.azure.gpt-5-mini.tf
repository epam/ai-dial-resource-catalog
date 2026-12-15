resource "aidial_model" "azure_gpt_5_mini" {
  bucket          = "platform"
  path            = "azure.gpt-5-mini"
  type            = "CHAT"
  display_name    = "GPT-5 mini"
  display_version = "2025-08-07"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-07-13"
  updated_at      = 1717113600000
  icon_url        = "gpt3.svg"
  description     = "GPT-5 mini - powers real-time experiences for apps and agents that require reasoning, tool calling to solve customer problems."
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
    max_total_tokens      = 400000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000025"
    }
    completion = {
      rate = "0.000002"
    }
    cache_read = {
      rate = "0.000000025"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5-mini"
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
