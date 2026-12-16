resource "aidial_model" "gcp_gemini_3_1_flash_lite_image" {
  bucket        = "platform"
  path          = "gcp.gemini-3.1-flash-lite-image"
  type          = "CHAT"
  display_name  = "Gemini 3.1 Flash-Lite Image (Nano Banana 2 Lite)"
  author        = "Google"
  provider_name = "gcp"
  icon_url      = "Gemini.svg"
  description   = "Gemini 3.1 Flash-Lite Image (Nano Banana 2 Lite) is our fastest image generation model enabling rapid creation and iteration."
  description_keywords = [
    "Text Generation",
    "Image Generation",
    "Image Editing",
  ]
  input_attachment_types = [
    "image/png",
    "image/jpeg",
    "image/webp",
    "image/heic",
    "image/heif",
  ]
  features = {
    auto_caching_supported = true
  }
  limits = {
    max_prompt_tokens     = 65536
    max_completion_tokens = 4096
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000025"
    }
    completion = {
      rate = "0.00003"
    }
    cache_read = {
      rate = "0.000000025"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-3.1-flash-lite-image"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        region              = "global"
        compatible_model_id = "gemini-3.1-flash-image-preview"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
