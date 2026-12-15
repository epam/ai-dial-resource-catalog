resource "aidial_model" "aws_google_gemma_4_31b" {
  bucket          = "platform"
  path            = "aws.google.gemma-4-31b"
  type            = "CHAT"
  display_name    = "Gemma 4 31B"
  display_version = "v1"
  author          = "Google"
  provider_name   = "aws"
  icon_url        = "Gemini.svg"
  description     = "Gemma 4 31B is Google's 30.7-billion parameter dense model with instruction tuning, built-in reasoning, native function calling, and multimodal input across text and image, supporting a 256K token context window."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Reasoning",
    "Functions",
  ]
  input_attachment_types = [
    "image/*",
  ]
  features = {
    tools_supported        = true
    auto_caching_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 256000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000014"
    }
    completion = {
      rate = "0.0000004"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "google.gemma-4-31b"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      endpoint = "https://bedrock-mantle.us-east-1.api.aws/openai/v1/chat/completions"
    },
  ]
  default_headers = {}
  interceptors    = []
}
