resource "aidial_model" "aws_anthropic_claude_opus_4_8" {
  bucket          = "platform"
  path            = "aws.anthropic.claude-opus-4-8"
  type            = "CHAT"
  display_name    = "Claude Opus 4.8"
  display_version = "v1"
  author          = "Anthropic"
  provider_name   = "aws"
  updated_at      = 1767225600000
  icon_url        = "anthropic.svg"
  description     = "Claude Opus 4.8 is Anthropic's most intelligent Opus model and the best generally available model for coding and agents, with deeper reasoning for enterprise workflows. Long-running agents: Claude Opus 4.8 sets a new bar for agentic workflows, pairing improved tool use with creative problem-solving across multi-step tasks. It is designed to work independently for longer, unblocking itself across multi-stage projects and complex dependency chains with minimal oversight. Coding: Claude Opus 4.8 is the best coding model for real-world work, and runs independently for longer than previous Opus models. It reads codebases like a subject matter expert and plans before it edits. On long, multi-stage tasks it keeps track of dependencies, gets unstuck on its own, and persists over hours with stronger memory and longer context. Enterprise workflows: Claude Opus 4.8 is built for scalable workflows. It is better at following instructions, staying in scope, and producing professional-grade outputs. It reasons across long documents, checks its work, and manages multi-stage projects end-to-end with professional polish on spreadsheets, slides, and docs. Financial analysis: Claude Opus 4.8 brings deeper reasoning and precision to financial workflows like investment research, earnings analysis, reading dense filings and charts at high fidelity and carrying context across an entire reporting cycle. Cybersecurity: Claude Opus 4.8 brings deeper reasoning to security workflows like threat intelligence synthesis, vulnerability finding, alert triage, and incident response. It holds long traces and large codebases in context to help catch subtle patterns and complex attack vectors. Computer use: Claude Opus 4.8 is Anthropic's most capable generally available computer-use model, pairing improved vision with deep reasoning for multi-step tasks that span multiple applications and require planning and judgment."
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
  override_name = "global.anthropic.claude-opus-4-8"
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
