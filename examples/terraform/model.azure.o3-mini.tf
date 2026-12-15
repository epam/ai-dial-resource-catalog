resource "aidial_model" "azure_o3_mini" {
  bucket          = "platform"
  path            = "azure.o3-mini"
  type            = "CHAT"
  display_name    = "o3 mini"
  display_version = "2025-01-31"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2026-11-19"
  updated_at      = 1696118400000
  icon_url        = "gpt3.svg"
  description     = "OpenAI's o3-mini is a cost-efficient reasoning model optimized for coding, math, and science tasks, offering faster responses and improved accuracy over its predecessors."
  description_keywords = [
    "Text Generation",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_total_tokens = 100000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000011"
    }
    completion = {
      rate = "0.0000044"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "o3-mini"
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
