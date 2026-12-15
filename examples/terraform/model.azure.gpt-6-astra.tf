resource "aidial_model" "azure_gpt_6_astra" {
  bucket          = "platform"
  path            = "azure.gpt-6-astra"
  type            = "CHAT"
  display_name    = "GPT-6 Astra"
  display_version = "2026-09-03"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2028-01-11"
  updated_at      = 1775001600000
  icon_url        = "gpt3.svg"
  description     = "GPT-6 Astra is the most capable model in the GPT-6 series, a frontier reasoning model for the most demanding professional and enterprise workloads. It supports multi-step reasoning with configurable reasoning effort and verbosity, code generation and debugging, long-document analysis over a 1M-token context window, text and image input, structured outputs, and tool-enabled agentic workflows including computer use. In certain circumstances Azure may apply enhanced safety controls when safety systems identify elevated risk."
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
  override_name = "gpt-6-astra"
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
