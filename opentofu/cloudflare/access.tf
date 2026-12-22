variable "access_allowed_email" {
  type      = string
  sensitive = true
}

resource "cloudflare_zero_trust_access_identity_provider" "google" {
  account_id = "ef65e1aa9b863febdb6c4c7cf771183d"
  name       = "Google"
  type       = "google"
  config = {
    client_id = "598259211642-p3pslljfoif69vr6ap8qgh4qod05tsh1.apps.googleusercontent.com"
  }
}

resource "cloudflare_zero_trust_access_policy" "allow_otknoy_google" {
  account_id = "ef65e1aa9b863febdb6c4c7cf771183d"
  name       = "allow-otknoy-google"
  decision   = "allow"
  connection_rules = {
    rdp = {}
  }
  include = [{
    login_method = {
      id = cloudflare_zero_trust_access_identity_provider.google.id
    }
  }]
  require = [{
    email = {
      email = var.access_allowed_email
    }
  }]
}

resource "cloudflare_zero_trust_access_application" "rss_reader" {
  account_id = "ef65e1aa9b863febdb6c4c7cf771183d"
  name       = "rss-reader"
  type       = "self_hosted"
  domain     = "rss-reader.otknoy.com"
  destinations = [{
    type = "public"
    uri  = "rss-reader.otknoy.com"
  }]
  app_launcher_visible      = true
  allowed_idps              = [cloudflare_zero_trust_access_identity_provider.google.id]
  auto_redirect_to_identity = true
  policies = [{
    id         = cloudflare_zero_trust_access_policy.allow_otknoy_google.id
    precedence = 1
  }]
  session_duration           = "24h"
  http_only_cookie_attribute = false
}
