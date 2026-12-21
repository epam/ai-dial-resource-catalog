resource "aidial_model" "gcp_claude_haiku_4_5_20251001" {
  bucket          = "platform"
  path            = "gcp.claude-haiku-4-5@20251001"
  type            = "CHAT"
  display_name    = "Claude Haiku 4.5"
  display_version = "20251001"
  author          = "Anthropic"
  provider_name   = "gcp"
  end_of_service  = "2027-02-28"
  updated_at      = 1738368000000
  icon_url        = "anthropic.svg"
  description     = "Claude Haiku 4.5 delivers near-frontier performance for a wide range of use cases, and stands out as one of the best coding and agent models–with the right speed and cost to power free products and high-volume user experiences."
  description_keywords = [
    "Text Generation",
  ]
  features = {
    auto_caching_supported = true
  }
  limits = {
    max_total_tokens      = 200000
    max_completion_tokens = 64000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000001"
    }
    completion = {
      rate = "0.000005"
    }
    cache_read = {
      rate = "0.0000001"
    }
    cache_write = {
      test = {
        field    = "ttl"
        operator = "=="
        value    = "1h"
      }
      if_true  = "0.000002"
      if_false = "0.00000125"
    }
  }
  input_attachment_types = [
    "text/*",
    "image/*",
    "application/json",
    "application/rtf",
    "application/xml",
    "application/pdf",
  ]
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "claude-haiku-4-5@20251001"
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
      id = "gcp.claude-haiku-4-5@20251001"
      extra_data = {
        region = "global"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
