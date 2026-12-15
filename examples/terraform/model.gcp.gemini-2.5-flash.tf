resource "aidial_model" "gcp_gemini_2_5_flash" {
  bucket         = "platform"
  path           = "gcp.gemini-2.5-flash"
  type           = "CHAT"
  display_name   = "Gemini 2.5 Flash"
  author         = "Google"
  provider_name  = "gcp"
  end_of_service = "2026-10-20"
  updated_at     = 1735689600000
  icon_url       = "Gemini.svg"
  description    = "Gemini 2.5 Flash is a thinking model that offers great, well-rounded capabilities. It is designed to offer a balance between price and performance."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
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
  override_name = "gemini-2.5-flash"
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
