resource "aidial_model" "azure_gpt_4o" {
  bucket          = "platform"
  path            = "azure.gpt-4o"
  type            = "CHAT"
  display_name    = "GPT-4o"
  display_version = "2024-11-20"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-04-14"
  updated_at      = 1696118400000
  icon_url        = "gpt3.svg"
  description     = "GPT-4o is a multimodal generative pre-trained transformer developed by OpenAI and released in November 2024."
  description_keywords = [
    "Text Generation",
  ]
  input_attachment_types = [
    "image/*",
  ]
  features = {
    auto_caching_supported = true
    tools_supported        = true
  }
  limits = {
    max_total_tokens = 8192
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000025"
    }
    completion = {
      rate = "0.00001"
    }
    cache_read = {
      rate = "0.00000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-4o"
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
