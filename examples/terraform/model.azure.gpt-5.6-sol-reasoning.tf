resource "aidial_model" "azure_gpt_5_6_sol_reasoning" {
  bucket          = "platform"
  path            = "azure.gpt-5.6-sol-reasoning"
  type            = "CHAT"
  display_name    = "GPT-5.6 Sol"
  display_version = "2026-07-09 (reasoning)"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2028-01-11"
  updated_at      = 1769904000000
  icon_url        = "gpt3.svg"
  description     = "gpt‑5.6‑sol is the flagship reasoning model in the GPT‑5.6 family, designed for the most complex, compute-intensive workloads. It combines deep reasoning, multi-agent orchestration, advanced coding capabilities, and a 1M-token context window to solve sophisticated problems across analysis, software engineering, research, and agentic workflows."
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
      if_true  = "0.000008"
      if_false = "0.000004"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00003"
      if_false = "0.00002"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000008"
      if_false = "0.0000004"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00001"
      if_false = "0.000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5.6-sol"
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
