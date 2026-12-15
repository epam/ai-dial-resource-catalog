resource "aidial_model" "azure_gpt_5_4_pro" {
  bucket          = "platform"
  path            = "azure.gpt-5.4-pro"
  type            = "CHAT"
  display_name    = "GPT-5.4 Pro"
  display_version = "2026-03-05"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-09-07"
  updated_at      = 1754006400000
  icon_url        = "gpt3.svg"
  description     = "GPT-5.4 Pro is the highest-compute variant of GPT-5.4, designed for the hardest reasoning, analysis and coding problems. It is available in the Responses API, accepts text and image input, and supports reasoning, functions and tools over a 1M-token context window."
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
    max_prompt_tokens     = 922000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00006"
      if_false = "0.00003"
    }
    completion = {
      test = {
        field    = "promptTokens"
        operator = ">"
        value    = 272000
      }
      if_true  = "0.00027"
      if_false = "0.00018"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5.4-pro"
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
