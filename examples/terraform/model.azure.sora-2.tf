resource "aidial_model" "azure_sora_2" {
  bucket          = "platform"
  path            = "azure.sora-2"
  type            = "CHAT"
  display_name    = "Sora 2"
  display_version = "2025-10-06"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2026-07-15"
  icon_url        = "gpt3.svg"
  description     = "Sora-2 is OpenAI's advanced video generation model, designed to take text, image, and video inputs and generate new videos with synchronized audio. Users can create videos up to 1080p resolution (20 seconds max) in various formats, generate content from text, or enhance and remix their own assets—now with built-in editing capabilities. Users can explore the Featured and Recent feeds which showcase community creations and offer inspiration for new ideas. Sora-2 builds on learnings from Sora, DALL·E, and GPT models, delivering realistic world simulation, physics-based generation, and audio support in most major languages. It's designed to give people expanded tools for storytelling, creative expression, and production workflows across marketing, e-commerce, entertainment, and education."
  description_keywords = [
    "Video Generation",
  ]
  input_attachment_types = [
    "video/*",
    "image/png",
    "image/jpeg",
  ]
  features = {
    system_prompt_supported = false
    temperature_supported   = true
  }
  defaults = {
    custom_fields = {
      configuration = {
        seconds                    = 4
        size                       = "720x1280"
        auto_crop_reference_images = true
      }
    }
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0"
    }
    completion = {
      rate = "0.2"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "sora-2"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
