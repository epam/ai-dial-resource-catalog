resource "aidial_model" "aws_deepseek_v3_2" {
  bucket          = "platform"
  path            = "aws.deepseek.v3.2"
  type            = "CHAT"
  display_name    = "DeepSeek V3.2"
  display_version = "v1"
  author          = "DeepSeek"
  provider_name   = "aws"
  updated_at      = 1740787200000
  icon_url        = "deepseek.svg"
  description     = "DeepSeek-V3.2 from DeepSeek harmonizes high computational efficiency with superior reasoning and agent performance. It builds on three main techniques: DeepSeek Sparse Attention for long-context efficiency, a scalable reinforcement learning framework, and a large-scale agentic task synthesis pipeline. This model excels at long-context reasoning and agentic tasks, efficiently handling extended inputs while maintaining strong accuracy. Its sparse attention design enables it to process complex, multi-step workflows without excessive compute costs. Overall, DeepSeek-V3.2 targets long-context reasoning, tool-using agents, and efficient deployment in production environments."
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
    max_total_tokens = 164000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000062"
    }
    completion = {
      rate = "0.00000185"
    }
  }
  upstreams     = []
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "deepseek.v3.2"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  default_headers = {}
  interceptors    = []
}
