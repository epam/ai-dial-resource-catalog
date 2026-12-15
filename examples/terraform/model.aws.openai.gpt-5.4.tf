resource "aidial_model" "aws_openai_gpt_5_4" {
  bucket          = "platform"
  path            = "aws.openai.gpt-5.4"
  type            = "CHAT"
  display_name    = "GPT-5.4"
  display_version = "v1"
  author          = "OpenAI"
  provider_name   = "aws"
  updated_at      = 1756598400000
  icon_url        = "gpt3.svg"
  description     = "GPT-5.4 brings frontier reasoning, coding, computer use, long-context workflows, and tool use to Amazon Bedrock. It helps developers build AI applications and production workflows that can interpret context, interact with tools, operate software environments, and verify outputs across multiple steps. GPT-5.4 is well suited for professional workflows that require reliable reasoning and action across complex business systems."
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
      if_true  = "0.000005"
      if_false = "0.0000025"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000225"
      if_false = "0.000015"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000005"
      if_false = "0.00000025"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "global.openai.gpt-5.4"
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
