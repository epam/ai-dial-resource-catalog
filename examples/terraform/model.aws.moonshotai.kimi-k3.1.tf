resource "aidial_model" "aws_moonshotai_kimi_k3_1" {
  bucket          = "platform"
  path            = "aws.moonshotai.kimi-k3.1"
  type            = "CHAT"
  display_name    = "Kimi K3.1 Pro - Highspeed"
  display_version = "v1"
  author          = "Moonshot AI"
  provider_name   = "aws"
  icon_url        = "kimi.svg"
  description     = "Kimi K3.1 Pro - Highspeed is Moonshot AI's most capable open-weight model, combining native vision with a 1-million-token context window for long-running coding and knowledge workflows that sustain context across large repositories, documents, and images."
  description_keywords = [
    "Text Generation",
    "Reasoning",
    "Image Recognition",
    "Functions",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 1000000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000004"
    }
    completion = {
      rate = "0.00002"
    }
    cache_read = {
      rate = "0.0000002"
    }
    cache_write = {
      rate = "0.000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "global.moonshotai.kimi-k3.1"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        compatible_model_id = "moonshotai.kimi-k2.5"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
