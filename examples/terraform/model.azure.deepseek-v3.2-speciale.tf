resource "aidial_model" "azure_deepseek_v3_2_speciale" {
  bucket         = "platform"
  path           = "azure.deepseek-v3.2-speciale"
  type           = "CHAT"
  display_name   = "DeepSeek V3.2 Speciale"
  author         = "DeepSeek"
  provider_name  = "azure"
  end_of_service = "2027-11-01"
  icon_url       = "deepseek.svg"
  description    = "DeepSeek V3.2 Speciale is a variant of DeepSeek V3.2 designed explicitly for maximum reasoning accuracy. It prioritizes raw reasoning depth over structured outputs, produces the strongest chain-of-thought trajectories in the DeepSeek family and targets Olympiad-style math and competitive programming problems. It does not support native function or tool calling."
  description_keywords = [
    "Text Generation",
    "Reasoning",
  ]
  features = {
    tools_supported = false
  }
  limits = {
    max_prompt_tokens     = 128000
    max_completion_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000058"
    }
    completion = {
      rate = "0.00000168"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "DeepSeek-V3.2-Speciale"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
