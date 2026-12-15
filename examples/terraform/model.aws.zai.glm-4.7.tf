resource "aidial_model" "aws_zai_glm_4_7" {
  bucket           = "platform"
  path             = "aws.zai.glm-4.7"
  type             = "CHAT"
  display_name     = "GLM 4.7"
  display_version  = "v1"
  author           = "Z.ai"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  icon_url         = "zai.svg"
  description      = "GLM 4.7 is a general-purpose language model in the GLM family with a focus on generating clean, modern front-end code and web interfaces. It can turn natural-language descriptions into structured HTML, CSS, and JavaScript while also supporting standard text and reasoning tasks. The model is positioned for developers who want high-quality UI outputs alongside general conversational and coding abilities. It remains compatible with typical LLM use cases such as question answering, summarization, and dialogue."
  description_keywords = [
    "Text Generation",
  ]
  features = {
    tools_supported = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 203000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000006"
    }
    completion = {
      rate = "0.0000022"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "zai.glm-4.7"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
