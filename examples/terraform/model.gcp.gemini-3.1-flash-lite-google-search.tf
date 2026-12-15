resource "aidial_model" "gcp_gemini_3_1_flash_lite_google_search" {
  bucket          = "platform"
  path            = "gcp.gemini-3.1-flash-lite-google-search"
  type            = "CHAT"
  display_name    = "Gemini 3.1 Flash-Lite"
  display_version = "Stable (with Google Search Grounding)"
  author          = "Google"
  provider_name   = "gcp"
  icon_url        = "Gemini.svg"
  description     = "Designed for high-volume, cost-sensitive traffic, Gemini 3.1 Flash Lite delivers a massive quality leap over previous Lite generations while matching the core performance of Gemini 2.5 Flash."
  description_keywords = [
    "Text Generation",
    "Google Search Grounding",
    "Image Recognition",
    "Video Recognition",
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
    max_prompt_tokens     = 1048576
    max_completion_tokens = 65536
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000025"
    }
    completion = {
      rate = "0.0000015"
    }
    cache_read = {
      rate = "0.000000025"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-3.1-flash-lite"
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
