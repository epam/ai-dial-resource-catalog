resource "aidial_model" "azure_o1" {
  bucket          = "platform"
  path            = "azure.o1"
  type            = "CHAT"
  display_name    = "o1"
  display_version = "2024-12-17"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2026-11-19"
  updated_at      = 1696118400000
  icon_url        = "gpt3.svg"
  description     = "The most capable model in the o1 series, offering enhanced reasoning abilities."
  description_keywords = [
    "Text Generation",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = false
    tools_supported         = true
  }
  limits = {
    max_total_tokens = 8192
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000015"
    }
    completion = {
      rate = "0.00006"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "o1"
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
