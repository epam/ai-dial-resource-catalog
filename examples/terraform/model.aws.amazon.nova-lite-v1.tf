resource "aidial_model" "aws_amazon_nova_lite_v1" {
  bucket          = "platform"
  path            = "aws.amazon.nova-lite-v1"
  type            = "CHAT"
  display_name    = "Nova Lite"
  display_version = "1.0"
  author          = "Amazon"
  provider_name   = "aws"
  updated_at      = 1727740800000
  icon_url        = "awc.svg"
  description     = "Nova Lite is a SOTA (State of the Art) model from AWS"
  description_keywords = [
    "Text Generation",
    "Image Recognition",
  ]
  input_attachment_types = [
    "*/*",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_total_tokens = 300000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000006"
    }
    completion = {
      rate = "0.00000024"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "amazon.nova-lite-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
