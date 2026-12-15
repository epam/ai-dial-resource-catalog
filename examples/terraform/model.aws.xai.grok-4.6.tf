resource "aidial_model" "aws_xai_grok_4_6" {
  bucket          = "platform"
  path            = "aws.xai.grok-4.6"
  type            = "CHAT"
  display_name    = "Grok 4.6"
  display_version = "v1"
  author          = "xAI"
  provider_name   = "aws"
  icon_url        = "grok.svg"
  description     = "Grok 4.6 is xAI's frontier model built for coding, agentic tasks, and knowledge work. It builds on previous generations of Grok with a particular focus on long-running agents and more ambitious interactive work. It offers 500K context window and configurable reasoning efforts (low, medium, high, xhigh)."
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
    max_total_tokens = 500000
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
  override_name = "global.xai.grok-4.6"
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
