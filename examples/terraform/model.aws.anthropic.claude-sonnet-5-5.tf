resource "aidial_model" "aws_anthropic_claude_sonnet_5_5" {
  bucket          = "platform"
  path            = "aws.anthropic.claude-sonnet-5-5"
  type            = "CHAT"
  display_name    = "Claude Sonnet 5.5"
  display_version = "v1"
  author          = "Anthropic"
  provider_name   = "aws"
  updated_at      = 1780272000000
  icon_url        = "anthropic.svg"
  description     = "Claude Sonnet 5.5 is a smarter, more efficient Sonnet. It's a clear leap forward from Sonnet 5 on coding and knowledge work, at a much lower cost per task. Coding: Sonnet 5.5 is Anthropic's strongest Sonnet model for coding. It builds features, reviews code, fixes bugs, and explains its changes clearly. It's built for everyday development at volume for defined coding tasks. Agents: Sonnet 5.5 can take on well-defined agent tasks. It handles investigation, review, and drafting at a cost that makes it practical to do repeatedly. Enterprise workflows: Sonnet 5.5 brings improvements across knowledge work and office tasks, from analysis to documents and slide decks. Its writing is clearer and more direct, so drafts need less cleanup. Financial analysis: Sonnet 5.5 handles high-volume financial work, from summarizing filings and earnings to drafting everyday analysis, at a cost that works at scale. Design and visual work: Sonnet 5.5 has a strong design sense. It turns prompts into slides, UI, diagrams, and user flows that are clearly structured and ready to refine, with thoughtful details like responsive layouts."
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
      rate = "0.000002"
    }
    completion = {
      rate = "0.00001"
    }
    cache_read = {
      rate = "0.0000001"
    }
    cache_write = {
      test = {
        field    = "ttl"
        operator = "=="
        value    = "1h"
      }
      if_true  = "0.000004"
      if_false = "0.0000025"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "global.anthropic.claude-sonnet-5-5"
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
