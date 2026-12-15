resource "aidial_model" "gcp_gemini_2_5_flash_lite" {
  bucket         = "platform"
  path           = "gcp.gemini-2.5-flash-lite"
  type           = "CHAT"
  display_name   = "Gemini 2.5 Flash-Lite"
  author         = "Google"
  provider_name  = "gcp"
  end_of_service = "2026-10-20"
  updated_at     = 1735689600000
  icon_url       = "Gemini.svg"
  description    = "Gemini 2.5 Flash-Lite is our most balanced Gemini model, optimized for low latency use cases. It comes with the same capabilities that make other Gemini 2.5 models helpful, such as the ability to turn thinking on at different budgets, connecting to tools like Grounding with Google Search and code execution, multimodal input, and a 1 million-token context length."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
  ]
  input_attachment_types = [
    "*/*",
  ]
  features = {
    tools_supported        = false
    auto_caching_supported = true
  }
  limits = {
    max_prompt_tokens     = 1048576
    max_completion_tokens = 65536
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000001"
    }
    completion = {
      rate = "0.0000003"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-2.5-flash-lite"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        region = "global"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
