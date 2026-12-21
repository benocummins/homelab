# Adopt records that already exist in Cloudflare instead of recreating them.
# Import ID format for v5 is "<zone_id>/<record_id>".
import {
  to = cloudflare_dns_record.com["grid_wildcard"]
  id = "${var.zone_id_com}/1e948b5e8443e2edbd4c11910db65c1b"
}

import {
  to = cloudflare_dns_record.com["proton_verification"]
  id = "${var.zone_id_com}/df03aae8877f3084be538b5c616b3cff"
}
