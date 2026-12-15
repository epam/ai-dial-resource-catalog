resource "aidial_model" "aws_amazon_nova_2_lite_v1_0" {
  bucket          = "platform"
  path            = "aws.amazon.nova-2-lite-v1:0"
  type            = "CHAT"
  display_name    = "Nova 2 Lite"
  display_version = "2.0"
  author          = "Amazon"
  provider_name   = "aws"
  updated_at      = 1759276800000
  icon_url        = "awc.svg"
  description     = "Nova 2 Lite is Amazon's cost-efficient multimodal model for simple automation, document processing, and customer support across text, images, and video."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Video Recognition",
    "Reasoning",
    "Functions",
  ]
  input_attachment_types = [
    "*/*",
  ]
  features = {
    tools_supported         = true
    system_prompt_supported = true
    temperature_supported   = false
    cache_supported         = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 1000000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000003"
    }
    completion = {
      rate = "0.0000025"
    }
    cache_read = {
      rate = "0.000000075"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "global.amazon.nova-2-lite-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        compatible_model_id = "amazon.nova-lite-v1:0"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
