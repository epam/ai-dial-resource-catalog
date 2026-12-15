resource "aidial_model" "aws_openai_gpt_6_luna" {
  bucket          = "platform"
  path            = "aws.openai.gpt-6-luna"
  type            = "CHAT"
  display_name    = "GPT-6 Luna"
  display_version = "v1"
  author          = "OpenAI"
  provider_name   = "aws"
  updated_at      = 1779062400000
  icon_url        = "gpt3.svg"
  description     = "GPT-6 Luna is designed for repeatable work at scale. It can summarize documents, extract information, and answer focused questions. It accepts text and images and returns text, including code. You can adjust its reasoning effort to fit your workload."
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
      if_true  = "0.0000002"
      if_false = "0.0000001"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00000075"
      if_false = "0.0000005"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00000002"
      if_false = "0.00000001"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00000025"
      if_false = "0.000000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "global.openai.gpt-6-luna"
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
