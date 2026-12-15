resource "aidial_model" "azure_gpt_6_1_sol" {
  bucket          = "platform"
  path            = "azure.gpt-6.1-sol"
  type            = "CHAT"
  display_name    = "GPT-6.1 Sol"
  display_version = "2026-09-29"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2028-03-11"
  updated_at      = 1775001600000
  icon_url        = "gpt3.svg"
  description     = "GPT-6.1 Sol is an efficient frontier reasoning model for complex professional and enterprise workloads. It is designed for problem-solving, software engineering, knowledge work, document understanding, and agent-assisted workflows, offering strong multi-step reasoning with multiple reasoning-effort settings, code generation, debugging and repository analysis, long-document analysis over a 1M-token context window, and tool-enabled agentic workflows with an efficient serving profile."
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
      if_true  = "0.0000002"
      if_false = "0.0000001"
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
  override_name = "gpt-6.1-sol"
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
