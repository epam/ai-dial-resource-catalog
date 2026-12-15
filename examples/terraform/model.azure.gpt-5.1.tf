resource "aidial_model" "azure_gpt_5_1" {
  bucket          = "platform"
  path            = "azure.gpt-5.1"
  type            = "CHAT"
  display_name    = "GPT-5.1"
  display_version = "2025-11-13"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-07-13"
  updated_at      = 1727654400000
  icon_url        = "gpt3.svg"
  description     = "GPT‑5.1 is ideal for tasks that require long-form reasoning and synthesis, such as analyzing complex documents or generating detailed reports, and for interactive workflows like spreadsheet editing, structured content creation, and coding assistance. It also excels in customizable communication, enabling tailored responses for support, education, and executive summaries across diverse domains."
  description_keywords = [
    "Image Recognition",
  ]
  input_attachment_types = [
    "image/*",
    "text/plain",
    "text/markdown",
    "application/pdf",
  ]
  features = {
    auto_caching_supported = true
    temperature_supported  = false
    tools_supported        = true
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000125"
    }
    completion = {
      rate = "0.00001"
    }
    cache_read = {
      rate = "0.000000125"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5.1"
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
