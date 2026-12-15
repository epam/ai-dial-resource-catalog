resource "aidial_model" "aws_qwen_qwen3_vl_235b_a22b_instruct" {
  bucket          = "platform"
  path            = "aws.qwen.qwen3-vl-235b-a22b-instruct"
  type            = "CHAT"
  display_name    = "Qwen3 VL 235B A22B"
  display_version = "v1"
  author          = "Qwen"
  provider_name   = "aws"
  description     = "Qwen3 VL 235B A22B is Qwen's vision-language mixture-of-experts model that processes text and images for visual reasoning and document understanding."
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
    max_total_tokens      = 256000
    max_completion_tokens = 8000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000053"
    }
    completion = {
      rate = "0.00000266"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "qwen.qwen3-vl-235b-a22b"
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
