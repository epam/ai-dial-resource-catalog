resource "aidial_model" "azure_o3_pro" {
  bucket          = "platform"
  path            = "azure.o3-pro"
  type            = "CHAT"
  display_name    = "o3 pro"
  display_version = "2025-06-10"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2026-11-19"
  updated_at      = 1717113600000
  icon_url        = "gpt3.svg"
  description     = "The o-series of models are trained with reinforcement learning to think before they answer and perform complex reasoning. The o3-pro model uses more compute to think harder and provide consistently better answers.\nKeep in mind, that a typical response time for the model is **a few minutes** depending on the size of the prompt."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_total_tokens      = 200000
    max_completion_tokens = 100000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00002"
    }
    completion = {
      rate = "0.00008"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "o3-pro"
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
