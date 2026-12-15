resource "aidial_toolset" "adas_mcp" {
  bucket                  = "platform"
  path                    = "adas-mcp"
  display_name            = "adas-mcp"
  forward_auth_token      = false
  forward_per_request_key = true
  endpoint                = "http://<svc>.<namespace>.svc.cluster.local/mcp"
  transport               = "HTTP"
  auth_settings = {
    authentication_type = "NONE"
  }
}
