resource "aidial_model" "azure_claude_haiku_4_5" {
  bucket         = "platform"
  path           = "azure.claude-haiku-4-5"
  type           = "CHAT"
  display_name   = "Claude Haiku 4.5"
  author         = "Anthropic"
  provider_name  = "azure"
  end_of_service = "2027-02-22"
  updated_at     = 1738368000000
  icon_url       = "anthropic.svg"
  description    = "Claude Haiku 4.5 delivers near-frontier performance for a wide range of use cases, and stands out as one of the best coding and agent models–with the right speed and cost to power free products and high-volume user experiences"
  description_keywords = [
    "Text Generation",
  ]
  input_attachment_types = [
    "image/*",
    "application/pdf",
  ]
  features = {
    cache_supported        = true
    tools_supported        = true
    auto_caching_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_prompt_tokens     = 200000
    max_completion_tokens = 64000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000001"
    }
    completion = {
      rate = "0.000005"
    }
    cache_read = {
      rate = "0.0000001"
    }
    cache_write = {
      rate = "0.00000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "claude-haiku-4-5"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
    anthropicMessages = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
