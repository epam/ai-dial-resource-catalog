resource "aidial_model" "gcp_gemini_decision_2" {
  bucket          = "platform"
  path            = "gcp.gemini-decision-2"
  type            = "CHAT"
  display_name    = "Gemini Decision 2"
  display_version = "Preview"
  author          = "Google"
  provider_name   = "gcp"
  icon_url        = "Gemini.svg"
  description     = "A specialized Gemini model available through the Decisions API. It evaluates 1 to 1,000 yes-or-no, multiple-choice, and rubric-scored questions against shared input (text, image, audio, video, or PDF) in a single prefill pass, and returns calibrated probabilities with zero generated output tokens."
  description_keywords = [
    "Image Recognition",
    "Video Recognition",
    "Audio Recognition",
  ]
  input_attachment_types = [
    "*/*",
  ]
  limits = {
    max_prompt_tokens = 262144
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000001"
    }
    completion = {
      rate = "0"
    }
  }
  override_name = "gemini-decision-2"
  interfaces = {
    geminiDecisions = {
      base_url = "dial-plugin://model-provider-vertexai"
    }
  }
  upstreams = [
    {
      id = "gcp.gemini-decision-2"
      extra_data = {
        region = "global"
      }
    },
  ]
  default_headers = {}
  interceptors    = []
}
