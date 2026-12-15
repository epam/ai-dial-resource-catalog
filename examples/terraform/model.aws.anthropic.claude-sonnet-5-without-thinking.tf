resource "aidial_model" "aws_anthropic_claude_sonnet_5_without_thinking" {
  bucket          = "platform"
  path            = "aws.anthropic.claude-sonnet-5-without-thinking"
  type            = "CHAT"
  display_name    = "Claude Sonnet 5"
  display_version = "v1 (without Thinking)"
  author          = "Anthropic"
  provider_name   = "aws"
  updated_at      = 1767225600000
  icon_url        = "anthropic.svg"
  description     = "Claude Sonnet 5 is Anthropic's most capable Sonnet model yet, built for coding, agents, and professional work at scale. It brings near-Opus intelligence to the model teams run every day, with the same balance of capability, cost, and speed teams already rely on Sonnet for. Agents: Claude Sonnet 5 can operate as both a lead agent and subagent in production pipelines, with reliable tool use and the cost profile to run high-volume agentic workloads at scale. Coding: Claude Sonnet 5 is built for everyday development work: building features, refactoring, and debugging across complex codebases without losing quality. Enterprise workflows: Claude Sonnet 5 reduces the rounds of editing needed to reach production-ready documents, spreadsheets, and presentations, making it a reliable everyday model for office tasks. Financial analysis: Claude Sonnet 5 pairs general intelligence improvements with stronger analysis and spreadsheet work, fitting high-volume financial workflows where precision and iteration speed matter. Computer use: Claude Sonnet 5 is an efficient computer-use model, making browser automation cost-effective enough to deploy across business tools at scale."
  description_keywords = [
    "Text Generation",
    "Reasoning",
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
    max_tokens = 64000
    custom_fields = {
      configuration = {
        thinking = {
          type = "disabled"
        }
      }
    }
  }
  limits = {
    max_total_tokens = 1000000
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
  override_name = "global.anthropic.claude-sonnet-5"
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
