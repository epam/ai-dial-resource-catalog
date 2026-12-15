resource "aidial_model" "gcp_gemini_2_5_pro_google_search" {
  bucket          = "platform"
  path            = "gcp.gemini-2.5-pro-google-search"
  type            = "CHAT"
  display_name    = "Gemini 2.5 Pro"
  display_version = "Stable (with Google Search Grounding)"
  author          = "Google"
  provider_name   = "gcp"
  end_of_service  = "2026-10-20"
  updated_at      = 1735689600000
  icon_url        = "Gemini.svg"
  description     = "Gemini 2.5 Pro is the most advanced reasoning Gemini model, capable of solving complex problems."
  description_keywords = [
    "Text Generation",
    "Google Search Grounding",
    "Image Recognition",
  ]
  input_attachment_types = [
    "*/*",
  ]
  features = {
    tools_supported        = true
    auto_caching_supported = true
  }
  defaults = {
    tools = [
      {
        type = "static_function"
        static_function = {
          name          = "google_search"
          description   = "Grounding with Google Search"
          configuration = {}
        }
      },
    ]
  }
  limits = {
    max_total_tokens      = 1048576
    max_completion_tokens = 65536
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000125"
    }
    completion = {
      rate = "0.00001"
    }
    cache_read = {
      rate = "0.000000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-2.5-pro"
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
