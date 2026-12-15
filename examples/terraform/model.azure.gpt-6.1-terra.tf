resource "aidial_model" "azure_gpt_6_1_terra" {
  bucket          = "platform"
  path            = "azure.gpt-6.1-terra"
  type            = "CHAT"
  display_name    = "GPT-6.1 Terra"
  display_version = "2026-10-26"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-10-26"
  updated_at      = 1780272000000
  icon_url        = "gpt3.svg"
  description     = "GPT-6.1 Terra is a reasoning model in the GPT-6.1 series for professional and enterprise workloads. It supports multi-step reasoning, code generation, long-document analysis over a 1M-token context window, text and image input, structured outputs, and tool-enabled agentic workflows including computer use."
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
      if_true  = "0.000002"
      if_false = "0.000001"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000075"
      if_false = "0.000005"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000001"
      if_false = "0.00000005"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.0000025"
      if_false = "0.00000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-6.1-terra"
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
