resource "aidial_model" "azure_gpt_6_sol" {
  bucket          = "platform"
  path            = "azure.gpt-6-sol"
  type            = "CHAT"
  display_name    = "GPT-6 Sol"
  display_version = "2026-09-22"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2028-03-11"
  updated_at      = 1775001600000
  icon_url        = "gpt3.svg"
  description     = "GPT-6 Sol is an efficient frontier reasoning model in the GPT-6 series for complex professional and enterprise workloads. It supports multi-step reasoning with configurable reasoning effort and verbosity, code generation and debugging, long-document analysis over a 1M-token context window, text and image input, structured outputs, and tool-enabled agentic workflows including computer use."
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
  override_name = "gpt-6-sol"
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
