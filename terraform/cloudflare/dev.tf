# builtbyjamie.dev: Email Routing (forward to a real mailbox).

resource "cloudflare_email_routing_settings" "dev" {
  zone_id = var.zone_id_dev
}

# Cloudflare emails this address a verification link; the rule below
# only works after that link is clicked.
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
    value = [var.forward_to]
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
