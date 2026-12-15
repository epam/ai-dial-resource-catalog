resource "aidial_application" "dial_scheduler" {
  bucket             = "platform"
  path               = "dial-scheduler"
  display_name       = "DIAL Scheduler"
  description        = "Schedule recurring or one-off runs of DIAL applications and models. Create, update, pause, resume, delete and manually run schedules, and inspect their run history."
  forward_auth_token = false
  max_retry_attempts = 1
  mcp = {
    endpoint                = "http://dial-scheduler-api/mcp"
    transport               = "HTTP"
    config_delivery         = "META"
    forward_per_request_key = true
  }
  external_services = {
    "dial-native" = {
      display_name = "DIAL Native"
      auth_settings = {
        authentication_type    = "DIAL_NATIVE"
        user_level_auth_status = "SIGNED_OUT"
        app_level_auth_status  = "SIGNED_IN"
      }
    }
  }
  allow_user_external_services = true
  routes = {
    main = {
      name         = "main"
      rewrite_path = true
      paths = [
        "/.*",
      ]
      methods = [
        "DELETE",
        "POST",
        "GET",
        "PATCH",
        "PUT",
      ]
      upstreams = [
        {
          endpoint = "http://dial-scheduler-api"
          weight   = 1
          tier     = 0
        },
      ]
      max_retry_attempts = 1
    }
  }
}
