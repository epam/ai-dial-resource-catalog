resource "aidial_model" "azure_gpt_5_pro" {
  bucket          = "platform"
  path            = "azure.gpt-5-pro"
  type            = "CHAT"
  display_name    = "GPT-5 Pro"
  display_version = "2025-10-06"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-04-07"
  updated_at      = 1727654400000
  icon_url        = "gpt3.svg"
  description     = "GPT-5 Pro is the highest-compute variant of GPT-5, designed for the hardest reasoning and analysis problems. It is available in the Responses API, accepts text and image input, and supports reasoning, structured outputs, functions and tools."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "OCR Extraction",
  ]
  input_attachment_types = [
    "application/pdf",
    "image/*",
  ]
  features = {
    temperature_supported = false
    tools_supported       = true
  }
  limits = {
    max_prompt_tokens     = 272000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000015"
    }
    completion = {
      rate = "0.00012"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5-pro"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
    openaiResponses = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
