resource "aidial_model" "gcp_claude_fable_5_1_default" {
  bucket        = "platform"
  path          = "gcp.claude-fable-5-1@default"
  type          = "CHAT"
  display_name  = "Claude Fable 5.1"
  author        = "Anthropic"
  provider_name = "gcp"
  updated_at    = 1780272000000
  icon_url      = "anthropic.svg"
  description   = "Claude Fable 5.1 is optimized for autonomous knowledge work and coding, handling long-running, complex, and asynchronous tasks."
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
      rate = "0.00001"
    }
    completion = {
      rate = "0.00005"
    }
    cache_read = {
      rate = "0.00000025"
    }
    cache_write = {
      test = {
        field    = "ttl"
        operator = "=="
        value    = "1h"
      }
      if_true  = "0.00002"
      if_false = "0.0000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "claude-fable-5-1@default"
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
      id = "gcp.claude-fable-5-1@default"
      extra_data = {
        region              = "global"
        compatible_model_id = "claude-opus-5-5@default"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
