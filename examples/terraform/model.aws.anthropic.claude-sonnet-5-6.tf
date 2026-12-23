resource "aidial_model" "aws_anthropic_claude_sonnet_5_6" {
  bucket          = "platform"
  path            = "aws.anthropic.claude-sonnet-5-6"
  type            = "CHAT"
  display_name    = "Claude Sonnet 5.6"
  display_version = "v1"
  author          = "Anthropic"
  provider_name   = "aws"
  updated_at      = 1790812800000
  icon_url        = "anthropic.svg"
  description     = "Claude Sonnet 5.6 is built for well-scoped coding, agent, and enterprise workloads. Typical uses include bug fixes, targeted code generation, data analysis, content creation, visual understanding, and agentic tool use. Adaptive thinking is always on, and you control its depth with effort."
  description_keywords = [
    "Text Generation",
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
    cache_supported        = true
    temperature_supported  = false
    tools_supported        = true
    auto_caching_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_prompt_tokens     = 1000000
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
      rate = "0.0000001"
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
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "global.anthropic.claude-sonnet-5-6"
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
      extra_data = {
        compatible_model_id = "anthropic.claude-sonnet-5-5"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
