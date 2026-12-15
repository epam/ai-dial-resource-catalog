resource "aidial_model" "gcp_text_multilingual_embedding_002" {
  bucket          = "platform"
  path            = "gcp.text-multilingual-embedding-002"
  type            = "EMBEDDING"
  display_name    = "text-multilingual-embedding-002"
  display_version = "Stable"
  author          = "Google"
  provider_name   = "gcp"
  end_of_service  = "2027-04-01"
  icon_url        = "Gemini.svg"
  description_keywords = [
    "Embedding",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = true
  }
  limits = {
    max_prompt_tokens = 2048
  }
  pricing = {
    unit = "char_without_whitespace"
    prompt = {
      rate = "0.000000025"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "text-multilingual-embedding-002"
  interfaces = {
    openaiEmbeddings = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
