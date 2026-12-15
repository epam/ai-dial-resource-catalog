resource "aidial_model" "aws_cohere_embed_multilingual_v3" {
  bucket               = "platform"
  path                 = "aws.cohere.embed-multilingual-v3"
  type                 = "EMBEDDING"
  display_name         = "Embed Multilingual"
  display_version      = "v3"
  author               = "Cohere"
  provider_name        = "aws"
  icon_url             = "Cohere.svg"
  description_keywords = []
  features = {
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_prompt_tokens = 512
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000001"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "cohere.embed-multilingual-v3"
  interfaces = {
    openaiEmbeddings = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
