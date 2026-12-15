resource "aidial_model" "aws_anthropic_claude_haiku_5_5" {
  bucket          = "platform"
  path            = "aws.anthropic.claude-haiku-5-5"
  type            = "CHAT"
  display_name    = "Claude Haiku 5.5"
  display_version = "v1"
  author          = "Anthropic"
  provider_name   = "aws"
  updated_at      = 1780272000000
  icon_url        = "anthropic.svg"
  description     = "Claude Haiku 5.5 is the fastest and most efficient model in the Claude 5.5 family, built for high-volume, latency-sensitive agentic work. It is Anthropic's most capable Haiku yet, a significant step up in capabilities over Haiku 4.5 across coding, tool use, computer use, and agents. High-volume text-based tasks: Haiku 5.5 powers high-volume product features and traditional natural language processing (NLP) tasks like classification, summarization, and text generation. Haiku 5.5's speed and cost make it practical to process large volumes of content. Real-time experiences: Haiku 5.5 is built for latency-sensitive use cases like chat, voice agents, live support, and in-app assistants, where speed matters most. Subagents: Haiku 5.5 is a fast, cost-efficient subagent for coding and well-defined tasks. A more intelligent model like Fable or Opus can plan the work and hand off subtasks to Haiku 5.5, making it practical to run many agents in parallel. Browser and desktop automation: Haiku 5.5 is a strong computer use subagent for repetitive tasks like form filling, data entry, and moving information between apps, and it stays cost-efficient at scale. Simple coding: Haiku 5.5 handles focused coding and multi-step tool use at a price and speed that make sense for daily use."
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
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 100000
      }
      if_true  = "0.0000005"
      if_false = "0.0000001"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 100000
      }
      if_true  = "0.0000025"
      if_false = "0.0000005"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 100000
      }
      if_true  = "0.00000005"
      if_false = "0.00000001"
    }
    cache_write = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 100000
      }
      if_true = {
        test = {
          field    = "ttl"
          operator = "=="
          value    = "1h"
        }
        if_true  = "0.000001"
        if_false = "0.000000625"
      }
      if_false = {
        test = {
          field    = "ttl"
          operator = "=="
          value    = "1h"
        }
        if_true  = "0.0000002"
        if_false = "0.000000125"
      }
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "global.anthropic.claude-haiku-5-5"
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
