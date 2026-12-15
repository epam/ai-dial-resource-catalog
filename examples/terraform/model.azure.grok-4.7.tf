resource "aidial_model" "azure_grok_4_7" {
  bucket         = "platform"
  path           = "azure.grok-4.7"
  type           = "CHAT"
  display_name   = "Grok 4.7"
  author         = "xAI"
  provider_name  = "azure"
  end_of_service = "2027-10-05"
  updated_at     = 1777593600000
  icon_url       = "grok.svg"
  description    = "Grok 4.7 is a Grok model for enterprise use cases such as data extraction, coding, text summarization and agentic applications. It accepts text and image input, supports tool calling, text and JSON output, and offers a 500K-token context window shared by input and output."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Functions",
  ]
  input_attachment_types = [
    "image/*",
  ]
  features = {
    tools_supported = true
  }
  limits = {
    max_total_tokens = 500000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000002"
    }
    completion = {
      rate = "0.000006"
    }
    cache_read = {
      rate = "0.0000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "grok-4.7"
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
