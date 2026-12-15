resource "aidial_model" "azure_gpt_5_2" {
  bucket          = "platform"
  path            = "azure.gpt-5.2"
  type            = "CHAT"
  display_name    = "GPT-5.2"
  display_version = "2025-12-11"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-06-08"
  updated_at      = 1754006400000
  icon_url        = "gpt3.svg"
  description     = "GPT‑5.2 is ideal for tasks that require long-form reasoning and synthesis, such as analyzing complex documents or generating detailed reports, and for interactive workflows like spreadsheet editing, structured content creation, and coding assistance. It also excels in customizable communication, enabling tailored responses for support, education, and executive summaries across diverse domains. GPT-5.2 is engineered for enterprise agent scenarios—delivering structured, auditable outputs, reliable tool use, and governed integrations. Unlike general-purpose models, GPT-5.2 is optimized for long-running, complex professional tasks and operational observability, making it the strategic choice for business-critical workflows."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "OCR Extraction",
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
  limits = {
    max_prompt_tokens     = 272000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000175"
    }
    completion = {
      rate = "0.000014"
    }
    cache_read = {
      rate = "0.000000175"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-5.2"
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
