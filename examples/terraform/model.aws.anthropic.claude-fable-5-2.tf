resource "aidial_model" "aws_anthropic_claude_fable_5_2" {
  bucket          = "platform"
  path            = "aws.anthropic.claude-fable-5-2"
  type            = "CHAT"
  display_name    = "Claude Fable 5.2"
  display_version = "v1"
  author          = "Anthropic"
  provider_name   = "aws"
  updated_at      = 1780272000000
  icon_url        = "anthropic.svg"
  description     = "Claude Fable 5.2 is Anthropic's frontier model for technical work, setting a new bar in coding, finance, and the sciences. Fable 5.2 takes on ambiguous problems for days, questions and verifies its own work, and orchestrates subagents to optimize results in a loop."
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
      rate = "0.000008"
    }
    completion = {
      rate = "0.00004"
    }
    cache_read = {
      rate = "0.0000002"
    }
    cache_write = {
      rate = "0.00001"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "global.anthropic.claude-fable-5-2"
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
        compatible_model_id = "anthropic.claude-fable-5"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
