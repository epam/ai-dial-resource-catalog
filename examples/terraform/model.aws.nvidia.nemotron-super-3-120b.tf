resource "aidial_model" "aws_nvidia_nemotron_super_3_120b" {
  bucket          = "platform"
  path            = "aws.nvidia.nemotron-super-3-120b"
  type            = "CHAT"
  display_name    = "NVIDIA Nemotron 3 Super 120B"
  display_version = "v1"
  author          = "NVIDIA"
  provider_name   = "aws"
  icon_url        = "nvidia.svg"
  description     = "NVIDIA Nemotron 3 Super is a 120B-parameter open hybrid MoE model that activates just 12B parameters for maximum compute efficiency and accuracy in complex multi-agent applications. It delivers up to 7x higher throughput for fast, cost-efficient inference on agentic workloads, while its long context window provides durable memory for long, multi-step tasks without losing focus. Fully open with weights, datasets, and recipes, the model is well suited for secure customization and deployment in advanced agent systems."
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
    max_total_tokens = 256000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000015"
    }
    completion = {
      rate = "0.00000065"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "nvidia.nemotron-super-3-120b"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
