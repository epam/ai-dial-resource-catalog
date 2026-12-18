resource "aidial_model" "gcp_claude_sonnet_5_default" {
  bucket        = "platform"
  path          = "gcp.claude-sonnet-5@default"
  type          = "CHAT"
  display_name  = "Claude Sonnet 5"
  author        = "Anthropic"
  provider_name = "gcp"
  updated_at    = 1767225600000
  icon_url      = "anthropic.svg"
  description   = "Anthropic's most powerful model for powering real-world agents, with industry leading capabilities around coding, computer use, cybersecurity, and working with office files like spreadsheets."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Functions",
  ]
  input_attachment_types = [
    "text/*",
    "image/*",
    "application/json",
    "application/rtf",
    "application/xml",
    "application/pdf",
  ]
  features = {
    temperature_supported  = false
    tools_supported        = true
    auto_caching_supported = true
  }
  defaults = {
    max_tokens = 64000
  }
  limits = {
    max_total_tokens      = 1000000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000002"
    }
    completion = {
      rate = "0.00001"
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
      if_true  = "0.000004"
      if_false = "0.0000025"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "claude-sonnet-5@default"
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
      id = "gcp.claude-sonnet-5@default"
      extra_data = {
        region = "global"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
