resource "aidial_model" "gcp_claude_opus_4_6_default" {
  bucket        = "platform"
  path          = "gcp.claude-opus-4-6@default"
  type          = "CHAT"
  display_name  = "Claude Opus 4.6"
  author        = "Anthropic"
  provider_name = "gcp"
  updated_at    = 1746057600000
  icon_url      = "anthropic.svg"
  description   = "Claude Opus 4.6 is the next generation of Anthropic’s most intelligent model, and the world’s best model for coding, enterprise agents, and professional work."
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
    auto_caching_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens      = 1000000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000005"
    }
    completion = {
      rate = "0.000025"
    }
    cache_read = {
      rate = "0.0000005"
    }
    cache_write = {
      rate = "0.00000625"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "claude-opus-4-6@default"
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
      id = "gcp.claude-opus-4-6@default"
      extra_data = {
        region = "global"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
