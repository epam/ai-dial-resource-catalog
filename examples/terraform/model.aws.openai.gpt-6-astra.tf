resource "aidial_model" "aws_openai_gpt_6_astra" {
  bucket          = "platform"
  path            = "aws.openai.gpt-6-astra"
  type            = "CHAT"
  display_name    = "GPT-6 Astra"
  display_version = "v1"
  author          = "OpenAI"
  provider_name   = "aws"
  updated_at      = 1777507200000
  icon_url        = "gpt3.svg"
  description     = "GPT-6 Astra is OpenAI's most capable model. It handles the hardest end-to-end work. Use it for complex reasoning, coding, computer use, research, and document creation."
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
      if_true  = "0.00002"
      if_false = "0.00001"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.000075"
      if_false = "0.00005"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.000002"
      if_false = "0.000001"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.000025"
      if_false = "0.0000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "global.openai.gpt-6-astra"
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
