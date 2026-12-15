resource "aidial_model" "aws_anthropic_claude_sonnet_4_5_20250929_v1_0" {
  bucket           = "platform"
  path             = "aws.anthropic.claude-sonnet-4-5-20250929-v1:0"
  type             = "CHAT"
  display_name     = "Claude Sonnet 4.5"
  display_version  = "v1"
  author           = "Anthropic"
  provider_name    = "aws"
  deprecation_date = "2026-10-08"
  end_of_service   = "2027-04-08"
  updated_at       = 1743465600000
  icon_url         = "anthropic.svg"
  description      = "Claude Sonnet 4.5 is our most capable model to date for building real-world agents and handling complex, long-horizon tasks–balancing the right speed and cost for high-volume use cases: Long-running agents: Power production-ready assistants for multi-step, real-time applications—from customer support automation to complex operational workflows that require peak accuracy, intelligence, and speed. Coding: Handle everyday development tasks with enhanced performance––or plan and execute complex software projects spanning hours or days––with the ability to save, maintain, and reference information across multiple sessions. Cybersecurity: Deploy agents that autonomously patch vulnerabilities before exploitation––shifting from reactive detection to proactive defense. Financial analysis: Conduct entry-level financial analysis, deliver advanced predictive analysis, or preemptively develop intelligent risk management strategies that leverage best-in-class domain knowledge. Computer use: Claude Sonnet 4.5 is our most accurate model for computer use, enabling developers to direct Claude to use computers the way people do. Research: Perform focused analysis across multiple data sources, turning expert analysis into final deliverables. Ideal for complex problem solving, rapid business intelligence, and real-time decision support."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "OCR Extraction",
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
    auto_caching_supported = true
  }
  defaults = {
    max_tokens = 4000
  }
  limits = {
    max_total_tokens = 200000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000003"
    }
    completion = {
      rate = "0.000015"
    }
    cache_read = {
      rate = "0.0000003"
    }
    cache_write = {
      test = {
        field    = "ttl"
        operator = "=="
        value    = "1h"
      }
      if_true  = "0.000006"
      if_false = "0.00000375"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "global.anthropic.claude-sonnet-4-5-20250929-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
