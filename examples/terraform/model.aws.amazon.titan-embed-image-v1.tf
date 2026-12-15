resource "aidial_model" "aws_amazon_titan_embed_image_v1" {
  bucket               = "platform"
  path                 = "aws.amazon.titan-embed-image-v1"
  type                 = "EMBEDDING"
  display_name         = "Titan Multimodal Embeddings G1"
  display_version      = "v1"
  author               = "Amazon"
  provider_name        = "aws"
  description_keywords = []
  features = {
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_prompt_tokens = 128
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000008"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "amazon.titan-embed-image-v1"
  interfaces = {
    openaiEmbeddings = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
