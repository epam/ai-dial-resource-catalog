resource "aidial_model" "aws_deepseek_r1_v1" {
  bucket           = "platform"
  path             = "aws.deepseek.r1-v1"
  type             = "CHAT"
  display_name     = "DeepSeek-R1"
  display_version  = "v1"
  author           = "DeepSeek"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  updated_at       = 1735689600000
  icon_url         = "deepseek.svg"
  description      = "DeepSeek-R1 provides customers a state-of-the-art reasoning model, optimized for general reasoning tasks, math, science, and code generation.\n\nThis model is created by DeepSeek and developed through a combination of cold-start data and reinforcement learning."
  description_keywords = [
    "Text Generation",
    "Reasoning",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_prompt_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000135"
    }
    completion = {
      rate = "0.0000054"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "us.deepseek.r1-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
