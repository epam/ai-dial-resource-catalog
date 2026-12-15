resource "aidial_model" "gcp_gemini_4_hydrogen" {
  bucket        = "platform"
  path          = "gcp.gemini-4-hydrogen"
  type          = "CHAT"
  display_name  = "Gemini 4 Hydrogen"
  author        = "Google"
  provider_name = "gcp"
  updated_at    = 1772323200000
  icon_url      = "Gemini.svg"
  description   = "Gemini 4 Hydrogen is built for speed and efficiency across everyday coding and agentic workflows, multimodal analysis, and tool use."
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
      rate = "0.0000015"
    }
    completion = {
      rate = "0.0000075"
    }
    cache_read = {
      rate = "0.000000075"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-4-hydrogen"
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
