resource "aidial_model" "azure_gpt_5_3_codex" {
  bucket          = "platform"
  path            = "azure.gpt-5.3-codex"
  type            = "CHAT"
  display_name    = "GPT-5.3 Codex"
  display_version = "2026-02-24"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-08-24"
  updated_at      = 1754006400000
  icon_url        = "gpt3.svg"
  description     = "a. Multimodal reasoning: Accepts both text and image inputs—ideal for reasoning across code, UI states, architecture diagrams, and design comps in single workflow. b. Context-aware code reviews: Surfaces critical flows and quality issues with AI-powered insights into your development surfaces. c. Asynchronous execution: Supports long-running tasks with model-guided loops that retain state and context across interactions. d. Repo-aware intelligence: Understands full repositories, enabling cohesive refactors, test automation, and visual verification via screenshots. With these capabilities, developers can leverage gpt-5.3-codex for a wide range of intelligent, multimodal development tasks. For developers seeking smarter, safer, and more integrated AI assistance, this model offers a powerful new tool in your AI toolkit."
  description_keywords = [
    "Text Generation",
    "Reasoning",
    "Image Recognition",
    "Functions",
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
  override_name = "gpt-5.3-codex"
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
