resource "aidial_model" "aws_meta_llama4_maverick_17b_instruct_v1" {
  bucket           = "platform"
  path             = "aws.meta.llama4-maverick-17b-instruct-v1"
  type             = "CHAT"
  display_name     = "Llama 4 Maverick 17B Instruct"
  display_version  = "v1.0"
  author           = "Meta"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  updated_at       = 1722470400000
  icon_url         = "llama.svg"
  description      = "Llama 4 Maverick offers unparalleled, industry-leading performance in image and text understanding with support for 12 languages, enabling the creation of sophisticated AI applications that bridge language barriers. As our product workhorse model for general assistant and chat use cases, Llama 4 Maverick is great for precise image understanding and creative writing. For developers, it offers state-of-the-art intelligence with high speed, optimized for best response quality on tone, and refusals."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
  ]
  features = {
    tools_supported = true
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000024"
    }
    completion = {
      rate = "0.00000097"
    }
  }
  input_attachment_types = [
    "image/*",
  ]
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "us.meta.llama4-maverick-17b-instruct-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
