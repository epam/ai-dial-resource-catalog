resource "aidial_model" "azure_text_embedding_3_small" {
  bucket          = "platform"
  path            = "azure.text-embedding-3-small"
  type            = "EMBEDDING"
  display_name    = "text-embedding-3-small"
  display_version = "1"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2028-02-09"
  updated_at      = 1630454400000
  icon_url        = "gpt3.svg"
  description     = ""
  description_keywords = [
    "Embedding",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = true
  }
  limits = {
    max_prompt_tokens = 8192
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000000022"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "text-embedding-3-small"
  interfaces = {
    openaiEmbeddings = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
