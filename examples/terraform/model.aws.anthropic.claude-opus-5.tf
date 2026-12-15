resource "aidial_model" "aws_anthropic_claude_opus_5" {
  bucket          = "platform"
  path            = "aws.anthropic.claude-opus-5"
  type            = "CHAT"
  display_name    = "Claude Opus 5"
  display_version = "v1"
  author          = "Anthropic"
  provider_name   = "aws"
  updated_at      = 1777593600000
  icon_url        = "anthropic.svg"
  description     = "Claude Opus 5 is Anthropic's most advanced Opus model, powering long-running agents while delivering improvements in coding and professional work. Coding: Claude Opus 5 is a step-change in coding for Opus-class models. It excels at long-horizon projects in large-scale codebases, handling the full lifecycle from architecture to deployment, including design-quality UI. It stays on track across extended, multi-stage work, so senior engineers can delegate their most complex projects. Agents: Claude Opus 5 is the Opus tier's strongest agentic model, reliably orchestrating complex multi-tool tasks. It plans deliberately, spins up and coordinates subagents, uses memory to learn across sessions, and drives long-running work forward with minimal oversight. Enterprise workflows: Claude Opus 5 is built for enterprise work, powering agents that run multi-day projects end-to-end. It follows instructions precisely, stays in scope, and produces professional-grade spreadsheets, slides, and docs. Financial analysis: Claude Opus 5 brings deeper reasoning and precision to financial workflows. It reads dense filings and charts with clarity and focus, carries context across an entire deal or reporting cycle, and handles the nuance of compliance-sensitive work. Vision: Claude Opus 5 is the best Opus model for vision. It can read dense documents, charts, screenshots, and diagrams at high fidelity, making it reliable for document extraction and interpreting complex real-world imagery. Computer use: Claude Opus 5 is a step-change in computer-use. It pairs high-resolution vision with deep reasoning, handling multi-step tasks that span multiple applications and require planning and judgment."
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
    tools_supported        = true
    temperature_supported  = false
    auto_caching_supported = true
  }
  defaults = {
    max_tokens = 32000
    custom_fields = {
      cache_breakpoint = null
    }
  }
  limits = {
    max_total_tokens = 1000000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000005"
    }
    completion = {
      rate = "0.000025"
    }
    cache_read = {
      rate = "0.0000005"
    }
    cache_write = {
      test = {
        field    = "ttl"
        operator = "=="
        value    = "1h"
      }
      if_true  = "0.00001"
      if_false = "0.00000625"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "global.anthropic.claude-opus-5"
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
