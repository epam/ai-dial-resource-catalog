resource "aidial_model" "aws_mistral_ministral_3_14b_instruct" {
  bucket           = "platform"
  path             = "aws.mistral.ministral-3-14b-instruct"
  type             = "CHAT"
  display_name     = "Ministral 14B 3.0"
  display_version  = "v1"
  author           = "Mistral AI"
  provider_name    = "aws"
  deprecation_date = "2026-10-25"
  end_of_service   = "2027-04-25"
  icon_url         = "mistral.svg"
  description      = "Ministral 14B 3.0 is Mistral AI's 14-billion parameter edge model optimized for on-device deployment with strong performance on knowledge and reasoning tasks."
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
      rate = "0.0000002"
    }
    completion = {
      rate = "0.0000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "mistral.ministral-3-14b-instruct"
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
