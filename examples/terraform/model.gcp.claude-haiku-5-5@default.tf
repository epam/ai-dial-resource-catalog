resource "aidial_model" "gcp_claude_haiku_5_5_default" {
  bucket        = "platform"
  path          = "gcp.claude-haiku-5-5@default"
  type          = "CHAT"
  display_name  = "Claude Haiku 5.5"
  author        = "Anthropic"
  provider_name = "gcp"
  updated_at    = 1780272000000
  icon_url      = "anthropic.svg"
  description   = "Claude Haiku 5.5 is the fastest and most efficient model in the Claude 5.5 family, built for high-volume, latency-sensitive agentic work. It is Anthropic's most capable Haiku yet, a significant step up in capabilities over Haiku 4.5 across coding, tool use, computer use, and agents."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Functions",
  ]
  input_attachment_types = [
    "text/*",
    "image/*",
    "application/pdf",
  ]
  features = {
    temperature_supported  = false
    tools_supported        = true
    auto_caching_supported = true
  }
  defaults = {
    max_tokens = 128000
  }
  limits = {
    max_total_tokens      = 1000000
    max_prompt_tokens     = 1000000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 100000
      }
      if_true  = "0.0000005"
      if_false = "0.0000001"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 100000
      }
      if_true  = "0.0000025"
      if_false = "0.0000005"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 100000
      }
      if_true  = "0.00000005"
      if_false = "0.00000001"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 100000
      }
      if_true = {
        test = {
          field    = "ttl"
          operator = "=="
          value    = "1h"
        }
        if_true  = "0.000001"
        if_false = "0.000000625"
      }
      if_false = {
        test = {
          field    = "ttl"
          operator = "=="
          value    = "1h"
        }
        if_true  = "0.0000002"
        if_false = "0.000000125"
      }
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "claude-haiku-5-5@default"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
    anthropicMessages = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      id = "gcp.claude-haiku-5-5@default"
      extra_data = {
        region = "global"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
