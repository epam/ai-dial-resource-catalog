resource "aidial_model" "azure_deepseek_v4_pro" {
  bucket          = "platform"
  path            = "azure.deepseek-v4-pro"
  type            = "CHAT"
  display_name    = "DeepSeek V4 Pro"
  display_version = "2026-04-23"
  author          = "DeepSeek"
  provider_name   = "azure"
  end_of_service  = "2028-02-22"
  icon_url        = "deepseek.svg"
  description     = "DeepSeek V4 Pro from DeepSeek is a Mixture-of-Experts model with 1.6T total parameters (49B activated) and a one-million-token context window. It is designed for high-precision tasks that require strong reasoning and deeper context understanding, such as multi-step reasoning, complex coding and debugging, long-document synthesis and agentic planning workflows."
  description_keywords = [
    "Text Generation",
    "Reasoning",
  ]
  features = {
    tools_supported = true
  }
  limits = {
    max_prompt_tokens     = 1000000
    max_completion_tokens = 384000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000174"
    }
    completion = {
      rate = "0.00000348"
    }
    cache_read = {
      rate = "0.000000145"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "DeepSeek-V4-Pro"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
