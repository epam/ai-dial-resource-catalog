resource "aidial_model" "aws_anthropic_claude_opus_4_1_20250805_v1_0" {
  bucket           = "platform"
  path             = "aws.anthropic.claude-opus-4-1-20250805-v1:0"
  type             = "CHAT"
  display_name     = "Claude Opus 4.1"
  display_version  = "v1"
  author           = "Anthropic"
  provider_name    = "aws"
  deprecation_date = "2026-07-08"
  end_of_service   = "2027-01-08"
  updated_at       = 1740787200000
  icon_url         = "anthropic.svg"
  description      = "The next generation of Anthropic’s most powerful model yet, Claude Opus 4.1 is an industry leader for coding. It delivers sustained performance on long-running tasks that require focused effort and thousands of steps, significantly expanding what AI agents can solve. Claude Opus 4.1 is ideal for powering frontier agent products and features."
  description_keywords = [
    "Text Generation",
  ]
  features = {
    cache_supported        = true
    tools_supported        = true
    auto_caching_supported = true
  }
  limits = {
    max_prompt_tokens     = 200000
    max_completion_tokens = 32000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000015"
    }
    completion = {
      rate = "0.000075"
    }
    cache_read = {
      rate = "0.0000015"
    }
    cache_write = {
      rate = "0.00001875"
    }
  }
  input_attachment_types = [
    "image/*",
    "text/plain",
    "application/pdf",
  ]
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "us.anthropic.claude-opus-4-1-20250805-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
