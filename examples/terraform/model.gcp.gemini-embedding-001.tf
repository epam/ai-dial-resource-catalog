resource "aidial_model" "gcp_gemini_embedding_001" {
  bucket        = "platform"
  path          = "gcp.gemini-embedding-001"
  type          = "EMBEDDING"
  display_name  = "Gemini Embedding 001"
  author        = "Google"
  provider_name = "gcp"
  icon_url      = "Gemini.svg"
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
      rate = "0.00000015"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "gemini-embedding-001"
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
