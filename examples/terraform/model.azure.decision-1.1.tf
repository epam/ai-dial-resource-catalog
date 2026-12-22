resource "aidial_model" "azure_decision_1_1" {
  bucket        = "platform"
  path          = "azure.decision-1.1"
  type          = "CHAT"
  display_name  = "Microsoft-Decision-1.1"
  author        = "Microsoft"
  provider_name = "azure"
  description   = "Microsoft-Decision-1.1 is a decision model for classification, routing, ranking, grading, and binary decisions. Unlike a generative LLM, it doesn't generate a free-form response or written rationale: it makes a focused judgment about text, JSON, or images and returns a typed, numerical decision (a probability, a selected option, or an ordered score)."
  description_keywords = [
    "Image Recognition",
  ]
  input_attachment_types = [
    "image/*",
  ]
  limits = {
    max_prompt_tokens = 32000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.000000042"
    }
    completion = {
      rate = "0"
    }
  }
  override_name = "decision-1.1"
  interfaces = {
    typesafeSystemOne = {
      base_url = "dial-plugin://model-provider-openai"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
