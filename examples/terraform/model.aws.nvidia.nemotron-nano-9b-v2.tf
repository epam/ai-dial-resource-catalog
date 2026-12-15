resource "aidial_model" "aws_nvidia_nemotron_nano_9b_v2" {
  bucket           = "platform"
  path             = "aws.nvidia.nemotron-nano-9b-v2"
  type             = "CHAT"
  display_name     = "NVIDIA Nemotron Nano 9B v2"
  display_version  = "v1"
  author           = "NVIDIA"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  icon_url         = "nvidia.svg"
  description      = "NVIDIA-Nemotron-Nano-9B-v2 is a 9B-parameter open model tailored for efficient reasoning, coding, and general chat on a single modern GPU. It’s part of NVIDIA’s Nemotron Nano family, optimized for high throughput and low memory usage in real-world applications. This model is ideal for deevlopers who want a cost-effective open model for reasoning, coding, and chat. The primary use-cases include RAG-based assistants, analytics and business intelligence copilots, and cost effective customer support bots."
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
    max_total_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000006"
    }
    completion = {
      rate = "0.00000023"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "nvidia.nemotron-nano-9b-v2"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
