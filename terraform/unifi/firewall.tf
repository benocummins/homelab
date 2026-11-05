# Existing zones, looked up read-only. Managed by hand until #41 imports them
data "unifi_firewall_zone" "gateway" {
  name = "Gateway"
}

data "unifi_firewall_zone" "iot" {
  name = "IoT"
}

data "unifi_firewall_zone" "kids" {
  name = "Kids"
}

# Gateway admin ports hardening (#33). Blocklist for now; allowlist upgrade tracked separately
resource "unifi_firewall_policy" "block_iot_gateway_admin" {
  name        = "Block IoT to Gateway admin"
  description = "Managed by Terraform. Blocks SSH and web UI on the gateway from IoT (#33)"
  action      = "BLOCK"
  protocol    = "tcp"
  ip_version  = "BOTH"
  logging     = true

  source = {
    zone_id         = data.unifi_firewall_zone.iot.id
    matching_target = "ANY"
  }

  destination = {
    zone_id            = data.unifi_firewall_zone.gateway.id
    matching_target    = "ANY"
    port_matching_type = "SPECIFIC"
    port               = "22,80,443"
  }
}

resource "unifi_firewall_policy" "block_kids_gateway_admin" {
  name        = "Block Kids to Gateway admin"
  description = "Managed by Terraform. Blocks SSH and web UI on the gateway from Kids (#33)"
  action      = "BLOCK"
  protocol    = "tcp"
  ip_version  = "BOTH"
  logging     = true

  source = {
    zone_id         = data.unifi_firewall_zone.kids.id
    matching_target = "ANY"
  }

  destination = {
    zone_id            = data.unifi_firewall_zone.gateway.id
    matching_target    = "ANY"
    port_matching_type = "SPECIFIC"
    port               = "22,80,443"
  }
}