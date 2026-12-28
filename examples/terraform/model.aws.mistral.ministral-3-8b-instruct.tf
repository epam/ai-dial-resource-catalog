resource "aidial_model" "aws_mistral_ministral_3_8b_instruct" {
  bucket           = "platform"
  path             = "aws.mistral.ministral-3-8b-instruct"
  type             = "CHAT"
  display_name     = "Ministral 3 8B"
  display_version  = "v1"
  author           = "Mistral AI"
  provider_name    = "aws"
  deprecation_date = "2026-10-25"
  end_of_service   = "2027-04-25"
  icon_url         = "mistral.svg"
  description      = "Ministral 3 8B is Mistral AI's 8-billion parameter compact model for edge and mobile deployment with efficient inference."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Functions",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 8000
  }
  limits = {
    max_total_tokens      = 128000
    max_completion_tokens = 8000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000015"
    }
    completion = {
      rate = "0.00000015"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "mistral.ministral-3-8b-instruct"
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
