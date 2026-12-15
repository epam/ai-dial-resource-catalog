resource "aidial_model" "gcp_veo_3_1_fast_generate" {
  bucket        = "platform"
  path          = "gcp.veo-3.1-fast-generate"
  type          = "CHAT"
  display_name  = "Veo 3.1 Fast for Video Generation"
  author        = "Google"
  provider_name = "gcp"
  icon_url      = "Gemini.svg"
  description   = "Google Veo 3 (and the updated Veo 3.1) is a state-of-the-art generative AI video model developed by Google DeepMind, designed to create high-definition, cinematic-quality video clips (up to 4K resolution) from text or image prompts."
  description_keywords = [
    "Video Generation",
  ]
  input_attachment_types = [
    "image/jpeg",
    "image/png",
    "video/mp4",
  ]
  features = {
    temperature_supported = true
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0"
    }
    completion = {
      rate = "0.10"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "veo-3.1-fast-generate-001"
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
