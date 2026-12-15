resource "aidial_model" "aws_anthropic_claude_opus_4_7" {
  bucket          = "platform"
  path            = "aws.anthropic.claude-opus-4-7"
  type            = "CHAT"
  display_name    = "Claude Opus 4.7"
  display_version = "v1"
  author          = "Anthropic"
  provider_name   = "aws"
  updated_at      = 1767225600000
  icon_url        = "anthropic.svg"
  description     = "Claude Opus 4.7 is Anthropic's most capable generally available model, advancing performance across coding, enterprise workflows, and long-running agentic tasks. Coding: Claude Opus 4.7 is built for agentic coding at scale, excelling at long-horizon projects, complex implementations, and polished UI design. It handles the full lifecycle from architecture to deployment, including design-quality UI so senior engineers can delegate complex work with confidence. Enterprise workflows: Claude Opus 4.7 sets the standard for enterprise knowledge work, carrying context across sessions to manage complex, multi-day projects end-to-end. It delivers professional polish on the documents, spreadsheets, and presentations that move work forward. Long-running agents: Claude Opus 4.7 powers production agentic workflows, orchestrating complex multi-tool tasks with industry-leading reliability. It plans deliberately, uses memory to learn across sessions, and drives long-running work forward with minimal oversight. Multimodal reasoning: Claude Opus 4.7 brings high-resolution vision to frontier multimodal reasoning, capturing fine detail in charts, diagrams, and complex document layouts alongside the surrounding context. Financial analysis: Claude Opus 4.7 brings frontier reasoning to financial workflows, reading dense filings and charts at high fidelity and carrying context across an entire deal or reporting cycle. It handles the nuance and precision that compliance-sensitive work demands. Cybersecurity: Claude Opus 4.7 supports security work that requires sustained focus across long traces and large codebases, surfacing subtle patterns during code review, triage, and investigation."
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
  override_name = "global.anthropic.claude-opus-4-7"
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
