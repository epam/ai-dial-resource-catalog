resource "aidial_model" "aws_xai_grok_4_7" {
  bucket          = "platform"
  path            = "aws.xai.grok-4.7"
  type            = "CHAT"
  display_name    = "Grok 4.7"
  display_version = "v1"
  author          = "xAI"
  provider_name   = "aws"
  updated_at      = 1777593600000
  icon_url        = "grok.svg"
  description     = "Grok 4.7 is xAI's frontier model, built for coding, agentic tasks, and knowledge work, with support for text and image input. It builds on previous generations of Grok with a focus on long-running agents and more ambitious interactive work. It offers a 524,288-token context window shared between input and output, and configurable reasoning efforts (low, medium, high, xhigh)."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Reasoning",
    "Functions",
  ]
  features = {
    tools_supported         = true
    system_prompt_supported = true
    temperature_supported   = false
    cache_supported         = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 524288
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000002"
    }
    completion = {
      rate = "0.000006"
    }
    cache_read = {
      rate = "0.0000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "global.xai.grok-4.7"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        compatible_model_id = "amazon.nova-pro-v1:0"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
