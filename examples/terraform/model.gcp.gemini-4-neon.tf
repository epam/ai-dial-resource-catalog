resource "aidial_model" "gcp_gemini_4_neon" {
  bucket        = "platform"
  path          = "gcp.gemini-4-neon"
  type          = "CHAT"
  display_name  = "Gemini 4 Neon"
  author        = "Google"
  provider_name = "gcp"
  updated_at    = 1772323200000
  icon_url      = "Gemini.svg"
  description   = "Gemini 4 Neon delivers high-performance coding, multi-step reasoning, and multimodal understanding at low latency for agentic enterprise workflows."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Functions",
    "Video Recognition",
    "Audio Recognition",
  ]
  input_attachment_types = [
    "*/*",
  ]
  features = {
    tools_supported        = true
    auto_caching_supported = true
  }
  limits = {
    max_total_tokens      = 1048576
    max_completion_tokens = 1048576
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000003"
    }
    completion = {
      rate = "0.000015"
    }
    cache_read = {
      rate = "0.00000015"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-4-neon"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        region              = "global"
        compatible_model_id = "gemini-3.8-flash"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
