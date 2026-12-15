resource "aidial_model" "azure_gpt_5_1_codex_max" {
  bucket          = "platform"
  path            = "azure.gpt-5.1-codex-max"
  type            = "CHAT"
  display_name    = "GPT-5.1 Codex Max"
  display_version = "2025-12-04"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-05-18"
  updated_at      = 1727654400000
  icon_url        = "gpt3.svg"
  description     = "GPT-5.1-Codex-Max is a version of GPT-5.1 optimized for agentic coding tasks in Codex or similar environments. It is available in the Responses API only, accepts text and image input, and supports structured outputs, functions, tools and parallel tool calling."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
  ]
  features = {
    auto_caching_supported = true
    temperature_supported  = false
    tools_supported        = true
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000125"
    }
    completion = {
      rate = "0.00001"
    }
    cache_read = {
      rate = "0.000000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5.1-codex-max"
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
