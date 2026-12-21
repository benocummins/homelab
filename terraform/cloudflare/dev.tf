# builtbyjamie.dev: Email Routing (forward to a real mailbox).

resource "cloudflare_email_routing_settings" "dev" {
  zone_id = var.zone_id_dev
}

# Cloudflare emails this address a verification link. The forwarding rule
# below is rejected (HTTP 400) until that link is clicked, so a first-time
# apply is two steps (see README.md in this folder):
#   1. tofu apply -target=cloudflare_email_routing_address.me
#   2. click the link, then run a normal tofu apply
resource "cloudflare_email_routing_address" "me" {
  account_id = var.account_id
  email      = var.forward_to
}

resource "cloudflare_email_routing_rule" "alerts" {
  zone_id = var.zone_id_dev
  name    = "alerts forward"
  enabled = true

  matchers = [{
    type  = "literal"
    field = "to"
    value = "alerts@builtbyjamie.dev"
  }]

  actions = [{
    type  = "forward"
    value = [cloudflare_email_routing_address.me.email]
  }]

  depends_on = [cloudflare_email_routing_settings.dev]
}

# Anything else sent to the .dev domain is dropped.
resource "cloudflare_email_routing_catch_all" "dev" {
  zone_id = var.zone_id_dev
  name    = "catch-all drop"
  enabled = true

  matchers = [{
    type = "all"
  }]

  actions = [{
    type = "drop"
  }]

  depends_on = [cloudflare_email_routing_settings.dev]
}
