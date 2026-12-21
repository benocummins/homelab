# builtbyjamie.com: Proton Mail DNS + the internal *.grid wildcard.

locals {
  zone = "builtbyjamie.com"

  proton_dkim_target = "d7mtorhhtz5hiampz7ltg3j5bskssfzcp6ke3uxi62pw5hahe6cda.domains.proton.ch"

  com_records = {
    mx_primary = {
      name     = local.zone
      type     = "MX"
      content  = "mail.protonmail.ch"
      priority = 10
    }
    mx_secondary = {
      name     = local.zone
      type     = "MX"
      content  = "mailsec.protonmail.ch"
      priority = 20
    }
    spf = {
      name    = local.zone
      type    = "TXT"
      content = "\"v=spf1 include:_spf.protonmail.ch ~all\""
    }
    dmarc = {
      name    = "_dmarc.${local.zone}"
      type    = "TXT"
      content = "\"v=DMARC1; p=reject; rua=mailto:jamie@builtbyjamie.com\""
    }
    dkim1 = {
      name    = "protonmail._domainkey.${local.zone}"
      type    = "CNAME"
      content = "protonmail.domainkey.${local.proton_dkim_target}"
    }
    dkim2 = {
      name    = "protonmail2._domainkey.${local.zone}"
      type    = "CNAME"
      content = "protonmail2.domainkey.${local.proton_dkim_target}"
    }
    dkim3 = {
      name    = "protonmail3._domainkey.${local.zone}"
      type    = "CNAME"
      content = "protonmail3.domainkey.${local.proton_dkim_target}"
    }
    # Already exists in Cloudflare: imported, not recreated (see imports.tf)
    proton_verification = {
      name    = local.zone
      type    = "TXT"
      content = "\"protonmail-verification=9d3327e98e391958f051dad316ed384e60fc8e22\""
    }
    # Already exists in Cloudflare: imported, not recreated (see imports.tf)
    grid_wildcard = {
      name    = "*.grid.${local.zone}"
      type    = "A"
      content = "10.17.20.12"
      comment = "This is to setup grid.builtbyjamie.com in Traefik March 2026"
    }
  }
}

resource "cloudflare_dns_record" "com" {
  for_each = local.com_records

  zone_id  = var.zone_id_com
  name     = each.value.name
  type     = each.value.type
  content  = each.value.content
  priority = try(each.value.priority, null)
  comment  = try(each.value.comment, null)
  ttl      = 1     # 1 = "Auto" in Cloudflare
  proxied  = false # mail and private-IP records must be DNS only
}
