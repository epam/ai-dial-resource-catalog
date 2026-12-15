resource "aidial_model" "aws_meta_llama3_8b_instruct_v1" {
  bucket           = "platform"
  path             = "aws.meta.llama3-8b-instruct-v1"
  type             = "CHAT"
  display_name     = "Llama 3 8B Instruct"
  display_version  = "v1"
  author           = "Meta"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  updated_at       = 1701388800000
  icon_url         = "llama.svg"
  description      = "Meta Llama 3-8B-Instruct is a large language model developed by Meta. It is part of the Meta Llama 3 family of models, which are pretrained and instruction tuned generative text models.\n\n\nThe Llama 3-8B-Instruct model is optimized for dialogue use cases and outperforms many of the available open source chat models on common industry benchmarks. It can be used for a variety of tasks such as question answering, language translation, sentiment analysis, and more. The model can be accessed using code examples in the AWS Command Line Interface (AWS CLI) and AWS SDKs, and it is also available in Amazon Bedrock for text generation [1][2]. The model was released on April 18, 2024 [3]."
  description_keywords = [
    "Text Generation",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_total_tokens = 8000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000003"
    }
    completion = {
      rate = "0.0000006"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "meta.llama3-8b-instruct-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
