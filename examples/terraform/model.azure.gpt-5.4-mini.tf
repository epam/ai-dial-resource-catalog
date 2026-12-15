resource "aidial_model" "azure_gpt_5_4_mini" {
  bucket          = "platform"
  path            = "azure.gpt-5.4-mini"
  type            = "CHAT"
  display_name    = "GPT-5.4 Mini"
  display_version = "2026-03-17"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-09-21"
  updated_at      = 1754006400000
  icon_url        = "gpt3.svg"
  description     = "GPT‑5.4‑mini is a compact, cost‑efficient model designed for reliable performance across high‑volume, everyday AI workloads."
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
    max_prompt_tokens     = 272000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000075"
    }
    completion = {
      rate = "0.0000045"
    }
    cache_read = {
      rate = "0.000000075"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5.4-mini"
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
