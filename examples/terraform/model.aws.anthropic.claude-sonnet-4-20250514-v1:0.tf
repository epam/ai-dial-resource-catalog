resource "aidial_model" "aws_anthropic_claude_sonnet_4_20250514_v1_0" {
  bucket           = "platform"
  path             = "aws.anthropic.claude-sonnet-4-20250514-v1:0"
  type             = "CHAT"
  display_name     = "Claude Sonnet 4"
  display_version  = "v1"
  author           = "Anthropic"
  provider_name    = "aws"
  deprecation_date = "2026-04-14"
  end_of_service   = "2026-10-14"
  updated_at       = 1740787200000
  icon_url         = "anthropic.svg"
  description      = "Claude Sonnet 4 balances impressive performance for coding with the right speed and cost for high-volume use cases: Coding: Handle everyday development tasks with enhanced performance-power code reviews, bug fixes, API integrations, and feature development with immediate feedback loops"
  description_keywords = [
    "Text Generation",
    "Image Recognition",
  ]
  input_attachment_types = [
    "image/*",
    "text/plain",
    "application/pdf",
  ]
  features = {
    cache_supported        = true
    tools_supported        = true
    auto_caching_supported = true
  }
  defaults = {
    max_tokens = 4000
  }
  limits = {
    max_total_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000003"
    }
    completion = {
      rate = "0.000015"
    }
    cache_read = {
      rate = "0.0000003"
    }
    cache_write = {
      rate = "0.00000375"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "us.anthropic.claude-sonnet-4-20250514-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
