resource "aidial_model" "aws_mistral_devstral_2_123b" {
  bucket           = "platform"
  path             = "aws.mistral.devstral-2-123b"
  type             = "CHAT"
  display_name     = "Devstral 2 123B"
  display_version  = "v1"
  author           = "Mistral AI"
  provider_name    = "aws"
  deprecation_date = "2026-09-30"
  end_of_service   = "2027-03-30"
  icon_url         = "mistral.svg"
  description      = "Devstral-2-123B-Instruct-2512 is an advanced agentic large language model specifically designed and optimized for software engineering tasks. With 123 billion parameters fine-tuned in FP8 format, this instruction-following model excels at autonomous coding workflows, achieving remarkable 72.2% accuracy on SWE-bench Verified, positioning it among the top-performing models in the industry.The model features a 256k token context window enabling deep understanding of large codebases, and native tool-calling capabilities that allow it to effectively explore repositories, edit multiple files simultaneously, and orchestrate complex software engineering workflows. Devstral 2 demonstrates exceptional performance across multilingual coding tasks (61.3% on SWE-bench Multilingual) and terminal operations (32.6% on Terminal Bench 2).Designed for enterprise-scale software engineering agents, Devstral 2 can be integrated with popular scaffolding tools including Cline, Claude Code, OpenHands, SWE Agent, and Mistral's own Vibe CLI. The model generalizes well across diverse prompts and coding environments, making it suitable for AI code assistants, automated code review, codebase migration, technical debt reduction, and intelligent IDE integrations.Built by Mistral AI with a focus on practical software engineering applications, Devstral 2 represents a significant advancement in agentic AI for development workflows, offering production-ready capabilities for organizations seeking to augment their engineering teams with AI assistance."
  description_keywords = [
    "Text Generation",
    "Reasoning",
  ]
  features = {
    tools_supported         = true
    system_prompt_supported = true
    temperature_supported   = false
  }
  defaults = {
    max_tokens = 32000
  }
  limits = {
    max_total_tokens = 256000
  }
  pricing = {
    unit = "token"
    prompt = {
      rate = "0.0000004"
    }
    completion = {
      rate = "0.000002"
    }
  }
  base_url      = "http://dial-model-provider/compat/bedrock"
  override_name = "mistral.devstral-2-123b"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
