resource "aidial_model" "azure_gpt_5_4" {
  bucket          = "platform"
  path            = "azure.gpt-5.4"
  type            = "CHAT"
  display_name    = "GPT-5.4"
  display_version = "2026-03-05"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-09-02"
  updated_at      = 1754006400000
  icon_url        = "gpt3.svg"
  description     = "GPT-5.4 is designed for advanced reasoning, large-scale document analysis, and complex professional workflows that require high accuracy and long context understanding. It excels at synthesizing information, generating structured reports, and assisting with coding, data analysis, and operational automation. Built for enterprise and agent-based scenarios, GPT-5.4 supports large context windows, reliable tool integration, and structured outputs, making it well suited for long-running analytical tasks and business-critical automation."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "OCR Extraction",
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
  override_name = "gpt-5.4"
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
