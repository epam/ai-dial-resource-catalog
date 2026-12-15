resource "aidial_model" "aws_zai_glm_4_7_flash" {
  bucket           = "platform"
  path             = "aws.zai.glm-4.7-flash"
  type             = "CHAT"
  display_name     = "GLM 4.7 Flash"
  display_version  = "v1"
  author           = "Z.ai"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  icon_url         = "zai.svg"
  description      = "GLM 4.7-Flash is a lightweight variant of GLM-4.7, using a mixture-of-experts architecture to reduce resource requirements while maintaining strong output quality. It is designed for scenarios where low latency and cost efficiency are important, such as interactive assistants or high-traffic services. The model retains the core text and code generation capabilities of GLM-4.7 in a smaller active-parameter footprint. It is a practical choice when deployment constraints limit the use of larger models."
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
      rate = "0.00000007"
    }
    completion = {
      rate = "0.0000004"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "zai.glm-4.7-flash"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
