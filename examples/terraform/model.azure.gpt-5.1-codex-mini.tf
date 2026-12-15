resource "aidial_model" "azure_gpt_5_1_codex_mini" {
  bucket          = "platform"
  path            = "azure.gpt-5.1-codex-mini"
  type            = "CHAT"
  display_name    = "GPT-5.1 Codex mini"
  display_version = "2025-11-13"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-05-15"
  updated_at      = 1727654400000
  icon_url        = "gpt3.svg"
  description     = "GPT-5.1 Codex mini is a smaller, more cost-effective, less-capable version of GPT-5.1-Codex."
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
      rate = "0.00000025"
    }
    completion = {
      rate = "0.000002"
    }
    cache_read = {
      rate = "0.000000025"
    }
  }
  input_attachment_types = [
    "image/*",
    "text/plain",
    "text/markdown",
    "application/pdf",
  ]
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5.1-codex-mini"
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
