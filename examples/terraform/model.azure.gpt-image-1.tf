resource "aidial_model" "azure_gpt_image_1" {
  bucket          = "platform"
  path            = "azure.gpt-image-1"
  type            = "CHAT"
  display_name    = "GPT Image 1"
  display_version = "2025-04-15"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2026-10-28"
  icon_url        = "gpt3.svg"
  description     = "GPT-image-1 builds upon the strengths of its predecessor, DALL-E, with significant enhancements:\n Granular instruction response: GPT-image-1 excels at understanding and executing detailed instructions, ensuring precise and accurate image generation.\n Text rendering: The model reliably renders text within images, enhancing its utility in creating educational materials and storybooks.\n Image input acceptance: Users can upload images and provide text prompts to generate new images or edit existing ones, offering a versatile tool for creative projects."
  description_keywords = [
    "Image Generation",
    "Image Editing",
  ]
  input_attachment_types = [
    "*/*",
  ]
  features = {
    system_prompt_supported = false
    temperature_supported   = true
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0"
    }
    completion = {
      rate = "0.04"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-image-1"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
