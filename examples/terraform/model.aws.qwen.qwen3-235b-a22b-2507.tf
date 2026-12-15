resource "aidial_model" "aws_qwen_qwen3_235b_a22b_2507" {
  bucket          = "platform"
  path            = "aws.qwen.qwen3-235b-a22b-2507"
  type            = "CHAT"
  display_name    = "Qwen3 235B A22B 2507"
  display_version = "v1"
  author          = "Qwen"
  provider_name   = "aws"
  description     = "Qwen3 235B A22B is Qwen's 235-billion parameter mixture-of-experts model with 22 billion active parameters, supporting text and code generation with a 256K context window."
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
      rate = "0.00000022"
    }
    completion = {
      rate = "0.00000088"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "qwen.qwen3-235b-a22b-2507-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        region              = "us-east-2"
        compatible_model_id = "amazon.nova-pro-v1:0"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
