resource "aidial_model" "azure_gpt_5_6_luna_with_web_search" {
  bucket          = "platform"
  path            = "azure.gpt-5.6-luna-with-web-search"
  type            = "CHAT"
  display_name    = "GPT-5.6 Luna"
  display_version = "2026-07-09 (with web search)"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2028-01-11"
  updated_at      = 1769904000000
  icon_url        = "gpt3.svg"
  description     = "gpt-5.6-luna is a fast, cost-efficient model with up to a 1M-token context window, optimized for low-latency inference, multilingual workloads, and large-context applications at scale."
  description_keywords = [
    "Text Generation",
    "Reasoning",
    "Image Recognition",
    "Functions",
  ]
  input_attachment_types = [
    "image/*",
    "application/pdf",
  ]
  features = {
    auto_caching_supported = true
    temperature_supported  = false
    tools_supported        = true
  }
  defaults = {
    tools = [
      {
        type = "static_function"
        static_function = {
          name = "web_search"
        }
      },
    ]
  }
  limits = {
    max_prompt_tokens     = 922000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000004"
      if_false = "0.0000002"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000018"
      if_false = "0.0000012"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00000004"
      if_false = "0.00000002"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000005"
      if_false = "0.00000025"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5.6-luna"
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
