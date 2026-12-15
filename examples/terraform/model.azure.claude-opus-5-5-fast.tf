resource "aidial_model" "azure_claude_opus_5_5_fast" {
  bucket         = "platform"
  path           = "azure.claude-opus-5-5-fast"
  type           = "CHAT"
  display_name   = "Claude Opus 5.5 Fast"
  author         = "Anthropic"
  provider_name  = "azure"
  end_of_service = "2027-01-15"
  updated_at     = 1780272000000
  icon_url       = "anthropic.svg"
  description    = "Claude Opus 5.5 Fast is Claude Opus 5.5 with significantly faster output at premium pricing. It keeps Opus 5.5's strengths in agentic coding, long-running agents, enterprise workflows, financial analysis, vision and computer use."
  description_keywords = [
    "Text Generation",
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
    cache_supported        = true
    temperature_supported  = false
    tools_supported        = true
    auto_caching_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_prompt_tokens     = 1000000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000008"
    }
    completion = {
      rate = "0.00004"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "claude-opus-5-5-fast"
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
