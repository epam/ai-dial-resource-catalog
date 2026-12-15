resource "aidial_model" "azure_gpt_4_1_mini" {
  bucket          = "platform"
  path            = "azure.gpt-4.1-mini"
  type            = "CHAT"
  display_name    = "GPT-4.1 Mini"
  display_version = "2025-04-14"
  author          = "OpenAI"
  provider_name   = "azure"
  end_of_service  = "2027-04-14"
  updated_at      = 1717113600000
  icon_url        = "gpt3.svg"
  description     = "The gpt-4.1 series is the latest iteration of the gpt-4o model family. This iteration of models is specifically targeted for better coding and instruction following, making it better at handling complex technical and coding problems."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "OCR Extraction",
  ]
  input_attachment_types = [
    "image/*",
  ]
  features = {
    auto_caching_supported = true
    tools_supported        = true
  }
  defaults = {
    stream_options = {
      include_usage = true
    }
  }
  limits = {
    max_total_tokens = 128000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000004"
    }
    completion = {
      rate = "0.0000016"
    }
    cache_read = {
      rate = "0.0000001"
    }
  }
  base_url      = "http://dial-model-provider/compat/openai"
  override_name = "gpt-4.1-mini"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
    openaiResponses = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
