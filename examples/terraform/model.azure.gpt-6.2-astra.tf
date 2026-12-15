resource "aidial_model" "azure_gpt_6_2_astra" {
  bucket          = "platform"
  path            = "azure.gpt-6.2-astra"
  type            = "CHAT"
  display_name    = "GPT-6.2 Astra"
  display_version = "2026-11-17"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-11-17"
  updated_at      = 1777593600000
  icon_url        = "gpt3.svg"
  description     = "GPT-6.2 Astra is OpenAI's most capable model for the hardest projects, from start to finish. It is a reasoning model with configurable reasoning effort and verbosity, text and image input, structured outputs, function and tool calling including computer use, and a 1M-token context window."
  description_keywords = [
    "Text Generation",
    "Reasoning",
    "Image Recognition",
    "Functions",
  ]
  input_attachment_types = [
    "image/*",
    "text/plain",
    "text/markdown",
    "application/pdf",
  ]
  features = {
    auto_caching_supported = true
    temperature_supported  = false
    tools_supported        = true
  }
  limits = {
    max_prompt_tokens     = 922000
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
      if_true  = "0.000016"
      if_false = "0.000008"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00006"
      if_false = "0.00004"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000008"
      if_false = "0.0000004"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00002"
      if_false = "0.00001"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-6.2-astra"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
    openaiResponses = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
