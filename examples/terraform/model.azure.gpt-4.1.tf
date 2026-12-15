resource "aidial_model" "azure_gpt_4_1" {
  bucket          = "platform"
  path            = "azure.gpt-4.1"
  type            = "CHAT"
  display_name    = "GPT-4.1"
  display_version = "2025-04-14"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-04-14"
  updated_at      = 1717113600000
  icon_url        = "gpt3.svg"
  description     = "GPT-4.1 is a flagship model for complex tasks. It is well suited for problem solving across domains."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
  ]
  input_attachment_types = [
    "image/*",
  ]
  features = {
    auto_caching_supported = true
    tools_supported        = true
  }
  limits = {
    max_total_tokens      = 1047576
    max_completion_tokens = 32768
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000002"
    }
    completion = {
      rate = "0.000008"
    }
    cache_read = {
      rate = "0.0000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-4.1"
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
