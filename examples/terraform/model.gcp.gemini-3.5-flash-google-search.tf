resource "aidial_model" "gcp_gemini_3_5_flash_google_search" {
  bucket          = "platform"
  path            = "gcp.gemini-3.5-flash-google-search"
  type            = "CHAT"
  display_name    = "Gemini 3.5 Flash"
  display_version = "Stable (with Google Search Grounding)"
  author          = "Google"
  provider_name   = "gcp"
  icon_url        = "Gemini.svg"
  description     = "Gemini 3.5 Flash provides sustained frontier-level intelligence optimized for real-world tasks at a higher speed and lower cost. Designed for the agentic era, it excels at sub-agent deployment, multi-step workflows, and long-horizon tasks at scale. This model is particularly effective for rapid agentic loops involving complex coding cycles and iterations."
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
    max_prompt_tokens     = 1048576
    max_completion_tokens = 65536
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000015"
    }
    completion = {
      rate = "0.000009"
    }
    cache_read = {
      rate = "0.00000015"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-3.5-flash"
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
