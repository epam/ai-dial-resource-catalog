resource "aidial_model" "azure_o3_deep_research" {
  bucket               = "platform"
  path                 = "azure.o3-deep-research"
  type                 = "CHAT"
  display_name         = "o3 Deep Research"
  display_version      = "2025-06-26"
  author               = "OpenAI"
  provider_name        = "azure"
  end_of_service       = "2026-11-19"
  description_keywords = []
  updated_at           = 1717200000000
  icon_url             = "gpt3.svg"
  description          = ""
  features = {
    system_prompt_supported = true
    temperature_supported   = true
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00001"
    }
    completion = {
      rate = "0.00004"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "o3-deep-research"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
