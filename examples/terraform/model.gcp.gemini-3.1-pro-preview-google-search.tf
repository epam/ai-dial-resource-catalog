resource "aidial_model" "gcp_gemini_3_1_pro_preview_google_search" {
  bucket          = "platform"
  path            = "gcp.gemini-3.1-pro-preview-google-search"
  type            = "CHAT"
  display_name    = "Gemini 3.1 Pro"
  display_version = "Preview (with Google Search Grounding)"
  author          = "Google"
  provider_name   = "gcp"
  icon_url        = "Gemini.svg"
  description     = "Gemini 3.1 Pro is designed to tackle the most challenging agentic problems with strong coding and state-of-the-art reasoning capabilities as well as complex multimodal understanding. Compared to Gemini 2.5 Pro, it improves significantly on complex instruction following and delivers outcomes with better output efficiency."
  description_keywords = [
    "Text Generation",
    "Google Search Grounding",
    "Image Recognition",
    "Functions",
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
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 200000
      }
      if_true  = "0.000004"
      if_false = "0.000002"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 200000
      }
      if_true  = "0.000018"
      if_false = "0.000012"
    }
    cache_read = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 200000
      }
      if_true  = "0.0000004"
      if_false = "0.0000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-3.1-pro-preview"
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
