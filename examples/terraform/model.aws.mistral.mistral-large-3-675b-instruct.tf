resource "aidial_model" "aws_mistral_mistral_large_3_675b_instruct" {
  bucket          = "platform"
  path            = "aws.mistral.mistral-large-3-675b-instruct"
  type            = "CHAT"
  display_name    = "Mistral Large 3"
  display_version = "v1"
  author          = "Mistral AI"
  provider_name   = "aws"
  icon_url        = "mistral.svg"
  description     = "Mistral Large 3 is Mistral AI's 675-billion parameter model with strong performance on coding, reasoning, and multilingual tasks."
  description_keywords = [
    "Text Generation",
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
    max_total_tokens      = 256000
    max_completion_tokens = 32000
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
  override_name = "mistral.mistral-large-3-675b-instruct"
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
