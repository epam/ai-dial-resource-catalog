resource "aidial_model" "aws_minimax_minimax_m2_1" {
  bucket           = "platform"
  path             = "aws.minimax.minimax-m2.1"
  type             = "CHAT"
  display_name     = "MiniMax M2.1"
  display_version  = "v1"
  author           = "MiniMax"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  icon_url         = "minimax.svg"
  description      = "MiniMax M2.1 is an open-weight language model focused on coding, tool use, and long-horizon task planning. It is trained and evaluated with an emphasis on practical benchmarks covering front-end, backend, and workflow automation scenarios. The model supports common inference frameworks and is intended as a general-purpose backbone for agent-based applications. It targets developers building autonomous systems that need reliable instruction following and multi-step execution."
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
  override_name = "minimax.minimax-m2.1"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
