resource "aidial_model" "aws_qwen_qwen3_next_80b_a3b_instruct" {
  bucket          = "platform"
  path            = "aws.qwen.qwen3-next-80b-a3b-instruct"
  type            = "CHAT"
  display_name    = "Qwen3 Next 80B A3B"
  display_version = "v1"
  author          = "Qwen"
  provider_name   = "aws"
  description     = "Qwen3 Next 80B A3B is Qwen's efficient mixture-of-experts model with 80B total and 3B active parameters for fast, cost-effective inference."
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
    max_total_tokens      = 256000
    max_completion_tokens = 8000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000014"
    }
    completion = {
      rate = "0.0000012"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "qwen.qwen3-next-80b-a3b"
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
