resource "aidial_model" "aws_openai_gpt_oss_safeguard_20b" {
  bucket          = "platform"
  path            = "aws.openai.gpt-oss-safeguard-20b"
  type            = "MODERATION"
  display_name    = "GPT OSS Safeguard 20B"
  display_version = "v1"
  author          = "OpenAI"
  provider_name   = "aws"
  icon_url        = "gpt3.svg"
  description     = "OpenAI's gpt-oss-safeguard-20B is a compact, open-weight safety model that lets you enforce your own moderation and compliance rules on any GPT-OSS deployment. It interprets natural-language safety policies and applies them to user prompts and model outputs, returning structured guidance or filtered text. This model is ideal for developers and platform teams who need cost effective policy-driven safety and moderation. The primary use-cases include Applying configurable safety policies to prompts/outputs, running local or edge moderation, and serving as a lightweight “safety layer” in front of open or proprietary LLMs."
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
      rate = "0.00000007"
    }
    completion = {
      rate = "0.0000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "openai.gpt-oss-safeguard-20b"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
