resource "aidial_model" "aws_xai_grok_4_3" {
  bucket          = "platform"
  path            = "aws.xai.grok-4.3"
  type            = "CHAT"
  display_name    = "Grok 4.3"
  display_version = "v1"
  author          = "xAI"
  provider_name   = "aws"
  icon_url        = "grok.svg"
  description     = "Grok 4.3 is a reasoning-first model that offers always-on and configurable reasoning effort (none, low, medium, high). Because reasoning is always active rather than optional, it behaves more consistently across multi-step agent loops than models that can skip thinking. It also offers strong tool use and instruction-following capabilities for building multi-step agents, and token efficiency to help keep high-volume inference cost-effective. Grok 4.3 is especially well suited to enterprise workloads such as contract review, case law research, credit agreement analysis, and financial document Q&A."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Reasoning",
    "Functions",
  ]
  input_attachment_types = [
    "image/*",
  ]
  features = {
    tools_supported         = true
    system_prompt_supported = true
    auto_caching_supported  = true
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 1000000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000125"
    }
    completion = {
      rate = "0.0000025"
    }
    cache_read = {
      rate = "0.0000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "xai.grok-4.3"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      endpoint = "https://bedrock-mantle.us-east-1.api.aws/openai/v1/chat/completions"
    },
  ]
  default_headers = {}
  interceptors    = []
}
