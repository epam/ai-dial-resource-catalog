resource "aidial_model" "aws_openai_gpt_oss_safeguard_120b" {
  bucket          = "platform"
  path            = "aws.openai.gpt-oss-safeguard-120b"
  type            = "MODERATION"
  display_name    = "GPT OSS Safeguard 120B"
  display_version = "v1"
  author          = "OpenAI"
  provider_name   = "aws"
  icon_url        = "gpt3.svg"
  description     = "OpenAI's gpt-oss-safeguard-120B scales policy-driven safety approach to a 120B-parameter model for maximum accuracy and nuance. It can reason through ambiguous cases, multi-step conversations, and domain-specific rules that smaller filters routinely miss. This model is ideal for enterprises and scaled platforms that require maximal safety accuracy and nuanced policy enforcement. The primary use-cases include high-stakes content moderation, compliance screening, safety analysis of conversations/logs, and centralized policy orchestration across many downstream models."
  description_keywords = [
    "Text Generation",
    "Reasoning",
  ]
  features = {
    tools_supported         = true
    system_prompt_supported = true
    temperature_supported   = false
  }
  defaults = {
    max_tokens = 16000
  }
  limits = {
    max_total_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000015"
    }
    completion = {
      rate = "0.0000006"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "openai.gpt-oss-safeguard-120b"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
