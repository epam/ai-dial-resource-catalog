resource "aidial_model" "aws_anthropic_claude_haiku_4_5_20251001_v1_0" {
  bucket          = "platform"
  path            = "aws.anthropic.claude-haiku-4-5-20251001-v1:0"
  type            = "CHAT"
  display_name    = "Claude Haiku 4.5"
  display_version = "v1"
  author          = "Anthropic"
  provider_name   = "aws"
  updated_at      = 1738368000000
  icon_url        = "anthropic.svg"
  description     = "Claude Haiku 4.5 delivers near-frontier performance for a wide range of use cases, and stands out as one of the best coding and agent models–with the right speed and cost to power free products and high-volume user experiences"
  description_keywords = [
    "Text Generation",
  ]
  features = {
    cache_supported        = true
    tools_supported        = true
    auto_caching_supported = true
  }
  limits = {
    max_total_tokens = 200000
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
    "image/*",
    "text/plain",
    "text/markdown",
    "application/pdf",
  ]
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "global.anthropic.claude-haiku-4-5-20251001-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
    anthropicMessages = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
