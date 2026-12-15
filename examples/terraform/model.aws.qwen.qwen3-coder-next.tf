resource "aidial_model" "aws_qwen_qwen3_coder_next" {
  bucket          = "platform"
  path            = "aws.qwen.qwen3-coder-next"
  type            = "CHAT"
  display_name    = "Qwen3 Coder Next"
  display_version = "v1"
  author          = "Qwen"
  provider_name   = "aws"
  description     = "Qwen3 Coder Next is Qwen's coding model with improved code generation, debugging, and software engineering capabilities."
  description_keywords = [
    "Text Generation",
    "Functions",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 16000
  }
  limits = {
    max_total_tokens      = 256000
    max_completion_tokens = 16000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000005"
    }
    completion = {
      rate = "0.0000012"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "qwen.qwen3-coder-next"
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
