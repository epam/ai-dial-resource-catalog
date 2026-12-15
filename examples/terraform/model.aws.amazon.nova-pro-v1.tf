resource "aidial_model" "aws_amazon_nova_pro_v1" {
  bucket          = "platform"
  path            = "aws.amazon.nova-pro-v1"
  type            = "CHAT"
  display_name    = "Nova Pro"
  display_version = "1.0"
  author          = "Amazon"
  provider_name   = "aws"
  updated_at      = 1727740800000
  icon_url        = "awc.svg"
  description     = "Nova Pro is Amazon's balanced multimodal model offering strong accuracy, speed, and cost for a wide range of tasks across text, images, and video."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Video Recognition",
  ]
  input_attachment_types = [
    "*/*",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = false
    cache_supported         = true
  }
  limits = {
    max_total_tokens = 300000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000008"
    }
    completion = {
      rate = "0.0000032"
    }
    cache_read = {
      rate = "0.0000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "amazon.nova-pro-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
