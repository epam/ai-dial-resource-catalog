resource "aidial_model" "gcp_gemini_2_5_flash_image" {
  bucket         = "platform"
  path           = "gcp.gemini-2.5-flash-image"
  type           = "CHAT"
  display_name   = "Gemini 2.5 Flash Image (Nano Banana)"
  author         = "Google"
  provider_name  = "gcp"
  end_of_service = "2027-03-15"
  updated_at     = 1748736000000
  icon_url       = "Gemini.svg"
  description    = "Gemini 2.5 Flash Image is optimized for image understanding and generation and offers a balance of price and performance. Gemini 2.5 Flash Image uses the speed and cost-effectiveness of Gemini 2.5 Flash to provide fast and efficient image generation and editing capabilities."
  description_keywords = [
    "Text Generation",
    "Image Generation",
  ]
  input_attachment_types = [
    "image/png",
    "image/jpeg",
    "image/webp",
    "image/heic",
  ]
  features = {
    tools_supported = true
  }
  limits = {
    max_total_tokens      = 32768
    max_completion_tokens = 32768
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000003"
    }
    completion = {
      rate = "0.00003"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-2.5-flash-image"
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
