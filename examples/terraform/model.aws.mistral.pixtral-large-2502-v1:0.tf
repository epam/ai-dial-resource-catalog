resource "aidial_model" "aws_mistral_pixtral_large_2502_v1_0" {
  bucket          = "platform"
  path            = "aws.mistral.pixtral-large-2502-v1:0"
  type            = "CHAT"
  display_name    = "Pixtral Large"
  display_version = "v1"
  author          = "Mistral AI"
  provider_name   = "aws"
  icon_url        = "mistral.svg"
  description     = "Pixtral Large is Mistral AI's 124-billion parameter multimodal model that processes text and images for visual reasoning and document understanding."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Functions",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 16000
  }
  limits = {
    max_total_tokens      = 128000
    max_completion_tokens = 16000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000002"
    }
    completion = {
      rate = "0.000006"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "us.mistral.pixtral-large-2502-v1:0"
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
