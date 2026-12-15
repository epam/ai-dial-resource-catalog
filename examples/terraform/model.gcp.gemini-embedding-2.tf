resource "aidial_model" "gcp_gemini_embedding_2" {
  bucket        = "platform"
  path          = "gcp.gemini-embedding-2"
  type          = "EMBEDDING"
  display_name  = "Gemini Embedding 2"
  author        = "Google"
  provider_name = "gcp"
  updated_at    = 1761955200000
  icon_url      = "Gemini.svg"
  description   = "[Gemini Embedding 2](https://ai.google.dev/gemini-api/docs/models/gemini-embedding-2) model.\n\nSee the [DIAL doc](https://github.com/epam/ai-dial-adapter-vertexai/?tab=readme-ov-file#gemini-embedding-2) for the request format."
  description_keywords = [
    "Embedding",
  ]
  features = {
    system_prompt_supported = false
    temperature_supported   = false
  }
  limits = {
    max_prompt_tokens = 8192
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-embedding-2"
  interfaces = {
    openaiEmbeddings = {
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
