resource "aidial_model" "azure_gpt_5_1_codex" {
  bucket          = "platform"
  path            = "azure.gpt-5.1-codex"
  type            = "CHAT"
  display_name    = "GPT-5.1 Codex"
  display_version = "2025-11-13"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-05-15"
  updated_at      = 1727654400000
  icon_url        = "gpt3.svg"
  description     = "GPT-5.1-Codex is a version of GPT-5 optimized for agentic coding tasks in Codex or similar environments. It's available in the Responses API only and the underlying model snapshot will be regularly updated. If you want to learn more about prompting GPT-5-Codex, refer to our dedicated guide"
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
  input_attachment_types = [
    "image/*",
    "text/plain",
    "text/markdown",
    "application/pdf",
  ]
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5.1-codex"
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
