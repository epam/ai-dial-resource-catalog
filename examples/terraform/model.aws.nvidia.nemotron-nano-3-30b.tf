resource "aidial_model" "aws_nvidia_nemotron_nano_3_30b" {
  bucket          = "platform"
  path            = "aws.nvidia.nemotron-nano-3-30b"
  type            = "CHAT"
  display_name    = "Nemotron Nano 3 30B"
  display_version = "v1"
  author          = "NVIDIA"
  provider_name   = "aws"
  icon_url        = "nvidia.svg"
  description     = "Nvidia Nemotron 3 Nano 30B is a 30B parameter hybrid MoE model with ~3B active parameters per token, combining Mamba and Transformer layers to deliver high reasoning accuracy at much lower latency than similarly sized dense models. It is well suited for codebase-scale analysis, multi-document reasoning, long logs, and extended agent workflows. The model is instruction-tuned as a general English and code assistant, with strong performance on coding, math, and tool-use tasks and mechanisms to control “reasoning budget” and verbosity."
  description_keywords = [
    "Text Generation",
  ]
  features = {
    tools_supported         = true
    system_prompt_supported = true
    temperature_supported   = false
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 256000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000006"
    }
    completion = {
      rate = "0.00000024"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "nvidia.nemotron-nano-3-30b"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
