resource "aidial_model" "azure_gpt_6_luna" {
  bucket          = "platform"
  path            = "azure.gpt-6-luna"
  type            = "CHAT"
  display_name    = "GPT-6 Luna"
  display_version = "2026-09-22"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2028-03-11"
  updated_at      = 1777593600000
  icon_url        = "gpt3.svg"
  description     = "GPT-6 Luna is the fast, cost-efficient model in the GPT-6 series, built for high-volume reasoning and agent workloads. It supports configurable reasoning effort and verbosity, code generation, long-document analysis over a 1M-token context window, text and image input, structured outputs, and tool-enabled agentic workflows including computer use."
  description_keywords = [
    "Text Generation",
    "Reasoning",
    "Image Recognition",
    "Functions",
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
      if_true  = "0.0000002"
      if_false = "0.0000001"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00000075"
      if_false = "0.0000005"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00000002"
      if_false = "0.00000001"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00000025"
      if_false = "0.000000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-6-luna"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
    openaiResponses = {
      mode = "passthrough"
    }
    openaiDecisions = {
      base_url = "dial-plugin://model-provider-openai"
      features = {
        autoCachingSupported = true
      }
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
