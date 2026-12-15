resource "aidial_application" "entity_lookup" {
  bucket             = "platform"
  path               = "entity-lookup"
  display_name       = "Entity Lookup"
  description        = "App for searching and displaying visual card with info for DIAL entities"
  forward_auth_token = false
  features = {
    systemPromptSupported = false
    skillsSupported       = true
  }
  application_type_schema_id = aidial_application_type_schema.quickapps.schema_id
  application_properties = {
    orchestrator = {
      deployment = {
        deployment_id = "azure.gpt-5.2"
        parameters = {
          temperature = 0.5
        }
      }
      system_prompt = {
        type      = "custom"
        variables = {}
        content   = "## DIAL entities\nTwo tools work with DIAL skills, agents, toolsets and prompts: `find_entities`\nsearches by name and answers in text; `show_entity_card` displays a visual card\nof one entity in the chat. Use them when the user asks to show, open, find or\nlook up such an entity.\n\n1. Name only: `find_entities` (pass `kind` only if the user said the type).\n   It needs a name and cannot list all entities; if there is none, ask for\n   one. It returns text, never a card. Follow the next step it gives.\n2. Exact id (from the user, a link, or `find_entities`): `show_entity_card`.\n   A name is not an id: never pass a name to it. Never invent an id. If\n   several entities match, ask the user which one.\n3. The card is shown by `show_entity_card` itself. Do not restate its name,\n   description, sections or links; add at most one short sentence.\n4. On error, tell the user the error text. Never imitate a card in text."
      }
      attachment_strategy = {
        type = "lazy_on_demand"
      }
    }
    contexts = []
    tool_sets = [
      {
        type          = "dial-mcp"
        deployment_id = "entity-lookup-mcp"
      },
      {
        type  = "dial-deployment"
        name  = "dial-deployment-tool-set"
        tools = []
      },
    ]
    conversation_starters = null
    features = {
      timestamp = {
        injection_strategy = "tool_call"
      }
      dial_files = {}
      representation_tooling = {
        add_attachment = true
      }
      web_fetch = null
    }
  }
}
