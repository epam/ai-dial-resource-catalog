resource "aidial_model" "aws_openai_gpt_6_sol" {
  bucket          = "platform"
  path            = "aws.openai.gpt-6-sol"
  type            = "CHAT"
  display_name    = "GPT-6 Sol"
  display_version = "v1"
  author          = "OpenAI"
  provider_name   = "aws"
  updated_at      = 1776643200000
  icon_url        = "gpt3.svg"
  description     = "GPT-6 Sol is designed for demanding development work. It can build features, debug and refactor code, and review code. It supports multi-step work across tools and apps. It accepts text and images and returns text, including code."
  description_keywords = [
    "Text Generation",
    "Reasoning",
    "Image Recognition",
    "Functions",
  ]
  input_attachment_types = [
    "image/*",
  ]
  features = {
    auto_caching_supported = true
    temperature_supported  = false
    tools_supported        = true
  }
  defaults = {
    max_completion_tokens = 16000
  }
  limits = {
    max_total_tokens      = 1050000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.000004"
      if_false = "0.000002"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.000015"
      if_false = "0.00001"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000004"
      if_false = "0.0000002"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.000005"
      if_false = "0.0000025"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "global.openai.gpt-6-sol"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      endpoint = "https://bedrock-runtime.us-east-1.amazonaws.com/openai/v1/chat/completions"
    },
  ]
  default_headers = {}
  interceptors    = []
}
