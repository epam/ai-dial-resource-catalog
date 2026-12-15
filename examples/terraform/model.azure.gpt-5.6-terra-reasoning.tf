resource "aidial_model" "azure_gpt_5_6_terra_reasoning" {
  bucket          = "platform"
  path            = "azure.gpt-5.6-terra-reasoning"
  type            = "CHAT"
  display_name    = "GPT-5.6 Terra"
  display_version = "2026-07-09 (reasoning)"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2028-01-11"
  updated_at      = 1769904000000
  icon_url        = "gpt3.svg"
  description     = "gpt‑5.6‑terra is a balanced reasoning model in the GPT‑5.6 family that delivers strong reasoning and tool-use capabilities with lower cost and high scalability. Designed for everyday enterprise workloads, Terra provides an optimal balance of performance, efficiency, and cost while supporting up to a 1M‑token context window for large-scale business applications."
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
    custom_fields = {
      configuration = {
        reasoning = {
          effort  = "medium"
          summary = "auto"
        }
      }
    }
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
      if_true  = "0.000004"
      if_false = "0.000002"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.000018"
      if_false = "0.000012"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000004"
      if_false = "0.0000002"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.000005"
      if_false = "0.0000025"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5.6-terra"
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
