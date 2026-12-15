resource "aidial_model" "aws_qwen_qwen3_32b" {
  bucket          = "platform"
  path            = "aws.qwen.qwen3-32b"
  type            = "CHAT"
  display_name    = "Qwen3 32B"
  display_version = "v1"
  author          = "Qwen"
  provider_name   = "aws"
  description     = "Qwen3 32B is Qwen's 32-billion parameter dense model with hybrid thinking modes for both fast responses and deep reasoning."
  description_keywords = [
    "Text Generation",
    "Reasoning",
    "Functions",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 8000
  }
  limits = {
    max_total_tokens      = 32000
    max_completion_tokens = 8000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000015"
    }
    completion = {
      rate = "0.0000006"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "qwen.qwen3-32b-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        compatible_model_id = "amazon.nova-pro-v1:0"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
