resource "aidial_model" "aws_amazon_nova_micro_v1" {
  bucket          = "platform"
  path            = "aws.amazon.nova-micro-v1"
  type            = "CHAT"
  display_name    = "Nova Micro"
  display_version = "1.0"
  author          = "Amazon"
  provider_name   = "aws"
  updated_at      = 1727740800000
  icon_url        = "awc.svg"
  description     = "Nova Micro is a SOTA (State of the Art) model from AWS"
  description_keywords = [
    "Text Generation",
    "Image Recognition",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_total_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000000035"
    }
    completion = {
      rate = "0.00000014"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "amazon.nova-micro-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
