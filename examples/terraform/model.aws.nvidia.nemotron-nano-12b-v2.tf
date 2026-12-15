resource "aidial_model" "aws_nvidia_nemotron_nano_12b_v2" {
  bucket           = "platform"
  path             = "aws.nvidia.nemotron-nano-12b-v2"
  type             = "CHAT"
  display_name     = "NVIDIA Nemotron Nano 12B v2 VL BF16"
  display_version  = "v1"
  author           = "NVIDIA"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  icon_url         = "nvidia.svg"
  description      = "NVIDIA-Nemotron-Nano-12B-v2-VL-BF16 brings multimodal understanding to the Nemotron Nano line, combining a 12.6B LLM with a capable vision encoder. It can analyze multiple high-resolution images (and videos) alongside long text prompts, excelling at visual QA, document intelligence, and media summarization. This model is ideal for teams building multimodal RAG and document/image understanding systems. The primary use-cases include Visual QA, document and slide understanding, multimodal assistants, and enterprise workflows combining images/docs with long text prompts."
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
    max_total_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000002"
    }
    completion = {
      rate = "0.0000006"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "nvidia.nemotron-nano-12b-v2"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
