resource "aidial_model" "azure_deepseek_v3_2" {
  bucket         = "platform"
  path           = "azure.deepseek-v3.2"
  type           = "CHAT"
  display_name   = "DeepSeek V3.2"
  author         = "DeepSeek"
  provider_name  = "azure"
  end_of_service = "2027-11-02"
  icon_url       = "deepseek.svg"
  description    = "DeepSeek V3.2 from DeepSeek harmonizes high computational efficiency with superior reasoning and agent performance. It builds on three main techniques: DeepSeek Sparse Attention for long-context efficiency, a scalable reinforcement learning framework, and a large-scale agentic task synthesis pipeline. It targets long-context reasoning, tool-using agents, and efficient deployment in production environments."
  description_keywords = [
    "Text Generation",
    "Reasoning",
  ]
  features = {
    tools_supported = true
  }
  limits = {
    max_prompt_tokens     = 128000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000062"
    }
    completion = {
      rate = "0.00000185"
    }
    cache_read = {
      rate = "0.00000031"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "DeepSeek-V3.2"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
