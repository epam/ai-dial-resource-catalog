resource "aidial_model" "aws_mistral_mistral_small_2402_v1_0" {
  bucket          = "platform"
  path            = "aws.mistral.mistral-small-2402-v1:0"
  type            = "CHAT"
  display_name    = "Mistral Small"
  display_version = "v1"
  author          = "Mistral AI"
  provider_name   = "aws"
  icon_url        = "mistral.svg"
  description     = "Mistral Small is Mistral AI's cost-efficient model optimized for low-latency tasks like classification, translation, and customer support."
  description_keywords = [
    "Text Generation",
    "Functions",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 4000
  }
  limits = {
    max_total_tokens      = 32000
    max_completion_tokens = 4000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000001"
    }
    completion = {
      rate = "0.000003"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "mistral.mistral-small-2402-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        compatible_model_id = "mistral.devstral-2-123b"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
