resource "aidial_model" "azure_gpt_image_1_5" {
  bucket          = "platform"
  path            = "azure.gpt-image-1.5"
  type            = "CHAT"
  display_name    = "GPT Image 1.5"
  display_version = "2025-12-16"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-06-16"
  icon_url        = "gpt3.svg"
  description     = "GPT Image 1.5 is OpenAI's latest image generation model, with better instruction following and adherence to prompts."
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
      rate = "0.000032"
    }
    cache_read = {
      rate = "0.00000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-image-1.5"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
