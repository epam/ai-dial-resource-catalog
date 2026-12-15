resource "aidial_model" "aws_openai_gpt_5_5" {
  bucket          = "platform"
  path            = "aws.openai.gpt-5.5"
  type            = "CHAT"
  display_name    = "GPT-5.5"
  display_version = "v1"
  author          = "OpenAI"
  provider_name   = "aws"
  updated_at      = 1764547200000
  icon_url        = "gpt3.svg"
  description     = "GPT-5.5 is OpenAI's most capable model, designed for advanced coding, research, analysis, software operation, document workflows, and long-running agentic tasks. GPT-5.5 can understand open-ended goals, use tools, reason across longer workflows, navigate ambiguity, and carry complex tasks through to completion with less orchestration."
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
    temperature_supported = false
    tools_supported       = true
  }
  defaults = {
    max_tokens = 16000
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
      if_true  = "0.00001"
      if_false = "0.000005"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.000045"
      if_false = "0.00003"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.000001"
      if_false = "0.0000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "global.openai.gpt-5.5"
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
