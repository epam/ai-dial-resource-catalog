resource "aidial_model" "aws_mistral_magistral_small_2509" {
  bucket          = "platform"
  path            = "aws.mistral.magistral-small-2509"
  type            = "CHAT"
  display_name    = "Magistral Small 2509"
  display_version = "v1"
  author          = "Mistral AI"
  provider_name   = "aws"
  icon_url        = "mistral.svg"
  description     = "Magistral Small 2509 is Mistral AI's reasoning model that uses chain-of-thought to solve complex math, coding, and logic problems."
  description_keywords = [
    "Text Generation",
    "Reasoning",
    "Image Recognition",
    "Functions",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens      = 128000
    max_completion_tokens = 40000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000005"
    }
    completion = {
      rate = "0.0000015"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "mistral.magistral-small-2509"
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
