resource "aidial_model" "aws_minimax_minimax_m2_5" {
  bucket          = "platform"
  path            = "aws.minimax.minimax-m2.5"
  type            = "CHAT"
  display_name    = "MiniMax M2.5"
  display_version = "v1"
  author          = "MiniMax"
  provider_name   = "aws"
  icon_url        = "minimax.svg"
  description     = "MiniMax M2.5 is an agent-native frontier model trained explicitly to reason efficiently, decompose tasks optimally, and complete complex workflows under real-world time and cost constraints. It combines high inference throughput with reinforcement learning focused on token-efficient reasoning and better decision-making in agentic scaffolds, making it well suited for production agents that handle full-stack software projects, research and analysis workflows, long-horizon planning, and multi-tool orchestration. The model is a strong fit for organizations that need both high-quality reasoning and predictable low latency."
  description_keywords = [
    "Text Generation",
    "Reasoning",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 196000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000003"
    }
    completion = {
      rate = "0.0000012"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "minimax.minimax-m2.5"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
