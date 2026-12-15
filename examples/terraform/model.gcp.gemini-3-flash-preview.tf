resource "aidial_model" "gcp_gemini_3_flash_preview" {
  bucket        = "platform"
  path          = "gcp.gemini-3-flash-preview"
  type          = "CHAT"
  display_name  = "Gemini 3 Flash Preview"
  author        = "Google"
  provider_name = "gcp"
  icon_url      = "Gemini.svg"
  description   = "Gemini 3 Flash combines Gemini 3 Pro's reasoning capabilities with the Flash line's levels on latency, efficiency, and cost. It not only enables everyday tasks with improved reasoning, but is designed to tackle the most complex agentic workflows."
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
    max_prompt_tokens     = 1048576
    max_completion_tokens = 65536
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000005"
    }
    completion = {
      rate = "0.000003"
    }
    cache_read = {
      rate = "0.00000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-3-flash-preview"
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
