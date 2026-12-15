resource "aidial_model" "aws_openai_gpt_oss_120b_1_0" {
  bucket          = "platform"
  path            = "aws.openai.gpt-oss-120b-1:0"
  type            = "CHAT"
  display_name    = "gpt-oss-120b"
  display_version = "v1"
  author          = "OpenAI"
  provider_name   = "aws"
  updated_at      = 1717200000000
  icon_url        = "gpt3.svg"
  description     = "OpenAI’s gpt-oss-120b and gpt-oss-20b models deliver performance comparable to and surpassing leading alternatives, particularly in coding, scientific analysis, and mathematical reasoning tasks. They excel for customers needing: Intelligent automation: Create agents that can access multiple tools, maintain context, and make reasoned decisions. Software development: Build and analyze code with models specifically optimized for programming tasks. Handle larger projects efficiently with extensive context understanding and detailed reasoning capabilities. Complex problem-solving and analysis: Solve sophisticated mathematical and analytical challenges with adjustable reasoning levels, perfect for financial planning, investment strategies, and multi-step problem solving. Scientific and research applications: Apply these models' strengths in scientific analysis and logical reasoning to research and discovery tasks, which is particularly effective when combined with calculation tools and external data sources through Strands Agents."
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
    max_tokens = 16000
  }
  limits = {
    max_total_tokens = 128000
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
  override_name = "openai.gpt-oss-120b-1:0"
  interfaces = {
    openaiChatCompletions = {
      mode = "passthrough"
    }
  }
  upstreams       = []
  default_headers = {}
  interceptors    = []
}
