resource "aidial_model" "gcp_claude_opus_5_5_default" {
  bucket        = "platform"
  path          = "gcp.claude-opus-5-5@default"
  type          = "CHAT"
  display_name  = "Claude Opus 5.5"
  author        = "Anthropic"
  provider_name = "gcp"
  updated_at    = 1780272000000
  icon_url      = "anthropic.svg"
  description   = "Claude Opus 5.5 is Anthropic's most capable Opus model. Better at coding, knowledge work, and long-running tasks. It's easier to collaborate with and more cost efficient than ever."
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
      rate = "0.000004"
    }
    completion = {
      rate = "0.00002"
    }
    cache_read = {
      rate = "0.0000002"
    }
    cache_write = {
      test = {
        field    = "ttl"
        operator = "=="
        value    = "1h"
      }
      if_true  = "0.000008"
      if_false = "0.000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "claude-opus-5-5@default"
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
      id = "gcp.claude-opus-5-5@default"
      extra_data = {
        region = "global"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
