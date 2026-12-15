resource "aidial_model" "azure_grok_4_1_fast_non_reasoning" {
  bucket         = "platform"
  path           = "azure.grok-4-1-fast-non-reasoning"
  type           = "CHAT"
  display_name   = "Grok 4.1 Fast Non-Reasoning"
  author         = "xAI"
  provider_name  = "azure"
  end_of_service = "2027-05-19"
  icon_url       = "grok.svg"
  description    = "Grok 4.1 Fast Non-Reasoning is a non-reasoning Grok model for enterprise use cases such as data extraction, coding, text summarization and agentic applications. It accepts text and image input, supports tool calling, and returns text output."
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
    max_prompt_tokens     = 128000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000002"
    }
    completion = {
      rate = "0.0000005"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "grok-4-1-fast-non-reasoning"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
