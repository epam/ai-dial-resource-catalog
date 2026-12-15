resource "aidial_model" "azure_kimi_k3_1_pro" {
  bucket          = "platform"
  path            = "azure.kimi-k3.1-pro"
  type            = "CHAT"
  display_name    = "Kimi K3.1 Pro"
  display_version = "2026-11-04"
  author          = "Moonshot AI"
  provider_name   = "azure"
  end_of_service  = "2027-11-04"
  icon_url        = "kimi.svg"
  description     = "Kimi K3.1 Pro is the first model in Moonshot AI's K3.1 series and its most capable 3T-class open-weight model to date. It is a natively multimodal reasoning model with text and image input, a 1M-token context window, always-on thinking and tool calling, built for long-running coding, agentic and knowledge workflows."
  description_keywords = [
    "Text Generation",
    "Reasoning",
    "Image Recognition",
    "Functions",
  ]
  input_attachment_types = [
    "image/*",
  ]
  features = {
    tools_supported = true
  }
  limits = {
    max_prompt_tokens     = 1000000
    max_completion_tokens = 262144
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000002"
    }
    completion = {
      rate = "0.00001"
    }
    cache_read = {
      rate = "0.0000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "Kimi-K3.1-Pro"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
