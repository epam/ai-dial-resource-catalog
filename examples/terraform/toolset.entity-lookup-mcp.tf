resource "aidial_toolset" "entity_lookup_mcp" {
  bucket       = "platform"
  path         = "entity-lookup-mcp"
  display_name = "Entity Lookup MCP Server"
  description  = "Toolset for searching and displaying visual card with info for DIAL entities"
  description_keywords = [
    "mcp",
    "dial",
    "entity",
    "card",
    "visual",
  ]
  forward_auth_token      = false
  forward_per_request_key = false
  max_retry_attempts      = 1
  endpoint                = "http://dial-entity-mcp-app/mcp"
  transport               = "HTTP"
  allowed_tools = [
    "find_entities",
    "show_entity_card",
  ]
  auth_settings = {
    authentication_type    = "OAUTH"
    client_id              = "<client-id>"
    authorization_endpoint = "https://<identity-provider>/authorize"
    token_endpoint         = "https://<identity-provider>/token"
    redirect_uri           = "https://<chat-origin>/auth/toolset-signin"
    scopes_supported = [
      "offline_access",
      "dial",
    ]
    dynamically_registered = false
  }
}
