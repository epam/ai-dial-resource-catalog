resource "aidial_model" "gcp_gemini_3_5_flash_lite" {
  bucket        = "platform"
  path          = "gcp.gemini-3.5-flash-lite"
  type          = "CHAT"
  display_name  = "Gemini 3.5 Flash-Lite"
  author        = "Google"
  provider_name = "gcp"
  updated_at    = 1772323200000
  icon_url      = "Gemini.svg"
  description_keywords = [
    "Text Generation",
    "Google Search Grounding",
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
    max_prompt_tokens     = 1048576
    max_completion_tokens = 65536
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000003"
    }
    completion = {
      rate = "0.0000025"
    }
    cache_read = {
      rate = "0.00000003"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-3.5-flash-lite"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        region = "global"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
