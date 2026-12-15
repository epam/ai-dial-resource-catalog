resource "aidial_model" "aws_meta_llama3_70b_instruct_v1" {
  bucket           = "platform"
  path             = "aws.meta.llama3-70b-instruct-v1"
  type             = "CHAT"
  display_name     = "Llama 3 70B Instruct"
  display_version  = "v1"
  author           = "Meta"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  updated_at       = 1701388800000
  icon_url         = "llama.svg"
  description      = "Llama 3 70B Instruct is Meta's 70-billion parameter instruction-tuned model with an 8K context window, optimized for dialogue and assistant-like tasks."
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
      rate = "0.00000265"
    }
    completion = {
      rate = "0.0000035"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "meta.llama3-70b-instruct-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
