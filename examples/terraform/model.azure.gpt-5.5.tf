resource "aidial_model" "azure_gpt_5_5" {
  bucket          = "platform"
  path            = "azure.gpt-5.5"
  type            = "CHAT"
  display_name    = "GPT-5.5"
  display_version = "2026-04-24"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-10-26"
  updated_at      = 1764547200000
  icon_url        = "gpt3.svg"
  description     = "GPT‑5.5 is OpenAI’s most advanced, agentic AI model, designed to independently plan and complete complex, multi-step tasks—like coding, research, and data analysis—with minimal guidance while improving efficiency and overall intelligence."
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
  override_name = "gpt-5.5"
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
