resource "aidial_model" "gcp_multimodalembedding_001" {
  bucket          = "platform"
  path            = "gcp.multimodalembedding@001"
  type            = "EMBEDDING"
  display_name    = "multimodalembedding"
  display_version = "001"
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
    unit = "token"
    prompt = {
      rate = "0.0000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/vertexai"
  override_name = "multimodalembedding@001"
  interfaces = {
    openaiEmbeddings = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
