resource "aidial_model" "aws_meta_llama3_1_70b_instruct_v1" {
  bucket           = "platform"
  path             = "aws.meta.llama3-1-70b-instruct-v1"
  type             = "CHAT"
  display_name     = "Llama 3.1 70B Instruct"
  display_version  = "v1"
  author           = "Meta"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  updated_at       = 1701388800000
  icon_url         = "llama.svg"
  description      = "Meta.llama3-1-70b-instruct-v1 is a part of the Llama 3.1 models released by Meta. It is the worlds largest publicly available large language model (LLM) and sets a new standard for AI.\n\nThis model is ideal for enterprise-level applications and research and development (R&D). It excels at tasks like synthetic data generation, general knowledge, long-form text generation, multilingual translation, machine translation, coding, math, tool use, enhanced contextual understanding, and advanced reasoning and decision-making [1]. It is also the first openly available model that rivals the top AI models when it comes to state-of-the-art capabilities in general knowledge, steerability, math, tool use, and multilingual translation"
  description_keywords = [
    "Text Generation",
  ]
  features = {
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_total_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000072"
    }
    completion = {
      rate = "0.00000072"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "us.meta.llama3-1-70b-instruct-v1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
