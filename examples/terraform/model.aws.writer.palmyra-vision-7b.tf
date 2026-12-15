resource "aidial_model" "aws_writer_palmyra_vision_7b" {
  bucket          = "platform"
  path            = "aws.writer.palmyra-vision-7b"
  type            = "CHAT"
  display_name    = "Palmyra Vision 7B"
  display_version = "v1"
  author          = "Writer"
  provider_name   = "aws"
  description     = "Palmyra Vision 7B is Writer's advanced multimodal language model, designed to interpret and generate text from images and video, providing robust visual analysis capabilities for enterprise needs. It excels at extracting handwritten text, interpreting complex charts and graphs, image-based compliance checks, and product description generation."
  description_keywords = [
    "Text Generation",
    "Image Recognition",
    "Functions",
  ]
  features = {
    tools_supported         = true
    system_prompt_supported = true
    temperature_supported   = false
  }
  limits = {
    max_total_tokens = 4000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.00000015"
    }
    completion = {
      rate = "0.0000006"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "writer.palmyra-vision-7b"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams = [
    {
      extra_data = {
        compatible_model_id = "amazon.nova-pro-v1:0"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
