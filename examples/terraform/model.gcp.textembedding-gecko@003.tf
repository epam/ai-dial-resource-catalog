resource "aidial_model" "gcp_textembedding_gecko_003" {
  bucket          = "platform"
  path            = "gcp.textembedding-gecko@003"
  type            = "EMBEDDING"
  display_name    = "textembedding-gecko"
  display_version = "003"
  author          = "Google"
  provider_name   = "gcp"
  end_of_service  = "2025-05-24"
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
      rate = "0.00000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "textembedding-gecko@003"
  interfaces = {
    openaiEmbeddings = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
