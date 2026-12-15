resource "aidial_model" "azure_gpt_image_2_5_flare" {
  bucket          = "platform"
  path            = "azure.gpt-image-2.5-flare"
  type            = "CHAT"
  display_name    = "GPT Image 2.5 Flare"
  display_version = "2026-09-08"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-09-09"
  icon_url        = "gpt3.svg"
  description     = "GPT Image 2.5 Flare is OpenAI's fastest model for high-quality, everyday image generation and editing."
  description_keywords = [
    "Image Generation",
  ]
  input_attachment_types = [
    "image/*",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = true
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000005"
    }
    completion = {
      rate = "0.00003"
    }
    cache_read = {
      rate = "0.00000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-image-2.5-flare"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
