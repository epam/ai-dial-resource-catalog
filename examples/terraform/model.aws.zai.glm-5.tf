resource "aidial_model" "aws_zai_glm_5" {
  bucket           = "platform"
  path             = "aws.zai.glm-5"
  type             = "CHAT"
  display_name     = "GLM 5"
  display_version  = "v1"
  author           = "Z.ai"
  provider_name    = "aws"
  deprecation_date = "2026-10-25"
  end_of_service   = "2027-04-25"
  icon_url         = "zai.svg"
  description      = "GLM 5 is a frontier-class, general-purpose large language model optimized for complex systems engineering and long-horizon agentic tasks. It builds on the GLM 4.5 agent-centric lineage and supports multi-step reasoning, advanced coding, strong math performance including AIME-style workloads, and tool-augmented workflows with long context support. The model is well suited for autonomous software engineering agents, data and systems troubleshooting, operations copilots, and high-end chat assistants that must break down complex tasks, call tools reliably, and reason over long sequences of instructions or documents."
  description_keywords = [
    "Text Generation",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 200000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000001"
    }
    completion = {
      rate = "0.0000032"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "zai.glm-5"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
