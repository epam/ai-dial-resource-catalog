resource "aidial_model" "aws_meta_llama4_scout_17b_instruct_v1" {
  bucket           = "platform"
  path             = "aws.meta.llama4-scout-17b-instruct-v1"
  type             = "CHAT"
  display_name     = "Llama 4 Scout 17B Instruct"
  display_version  = "v1.0"
  author           = "Meta"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  updated_at       = 1722470400000
  icon_url         = "llama.svg"
  description      = "Llama 4 Scout, is a general purpose model with 17 billion active parameters, 16 experts, and 109 billion total parameters that delivers state-of-the-art performance for its class. Scout dramatically increases the supported context length from 128K in Llama 3 to an industry leading 10 million tokens. This opens up a world of possibilities, including multi-document summarization, parsing extensive user activity for personalized tasks, and reasoning over vast codebases."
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
      rate = "0.00000017"
    }
    completion = {
      rate = "0.00000066"
    }
  }
  input_attachment_types = [
    "image/*",
  ]
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "us.meta.llama4-scout-17b-instruct-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
