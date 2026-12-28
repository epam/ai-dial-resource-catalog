resource "aidial_model" "aws_moonshotai_kimi_k2_5" {
  bucket           = "platform"
  path             = "aws.moonshotai.kimi-k2.5"
  type             = "CHAT"
  display_name     = "Kimi K2.5"
  display_version  = "v1"
  author           = "Moonshot AI"
  provider_name    = "aws"
  deprecation_date = "2026-10-25"
  end_of_service   = "2027-04-25"
  icon_url         = "kimi.svg"
  description      = "Kimi K2.5 brings together strong vision, language, and code capabilities in a single natively multimodal architecture. It handles complex tasks that mix images and text—such as generating code from UI mockups or analyzing visual documents—with high accuracy. The model’s “thinking” mode enables deep, deliberate reasoning, while “instant” mode provides fast responses for interactive use. Its built-in support for tool use and agent orchestration makes it highly effective for building sophisticated multimodal assistants."
  description_keywords = [
    "Text Generation",
    "Reasoning",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 256000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000006"
    }
    completion = {
      rate = "0.000003"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "moonshotai.kimi-k2.5"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
