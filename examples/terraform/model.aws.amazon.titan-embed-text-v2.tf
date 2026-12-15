resource "aidial_model" "aws_amazon_titan_embed_text_v2" {
  bucket               = "platform"
  path                 = "aws.amazon.titan-embed-text-v2"
  type                 = "EMBEDDING"
  display_name         = "Titan Text Embeddings V2"
  display_version      = "v2.0"
  author               = "Amazon"
  provider_name        = "aws"
  description_keywords = []
  features = {
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_prompt_tokens = 8192
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "amazon.titan-embed-text-v2:0"
  interfaces = {
    openaiEmbeddings = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
