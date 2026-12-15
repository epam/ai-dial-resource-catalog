resource "aidial_model" "gcp_gemini_3_8_flash_google_search" {
  bucket          = "platform"
  path            = "gcp.gemini-3.8-flash-google-search"
  type            = "CHAT"
  display_name    = "Gemini 3.8 Flash"
  display_version = "Stable (with Google Search Grounding)"
  author          = "Google"
  provider_name   = "gcp"
  updated_at      = 1772323200000
  icon_url        = "Gemini.svg"
  description     = "Gemini 3.8 Flash delivers strong agentic coding and multimodal understanding at Flash-tier cost and speed. It features a 1M token context window, multimodal understanding across text, images, video, audio and PDF files."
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
  defaults = {
    custom_fields = {
      configuration = {
        thinking = {
          include_thoughts = true
          thinking_budget  = -1
        }
      }
    }
    tools = [
      {
        type = "static_function"
        static_function = {
          name = "google_search"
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
      rate = "0.00000075"
    }
    completion = {
      rate = "0.00000375"
    }
    cache_read = {
      rate = "0.000000075"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-3.8-flash"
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
