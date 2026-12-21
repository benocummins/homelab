variable "account_id" {
  description = "Cloudflare account ID"
  type        = string
}

variable "zone_id_com" {
  description = "Zone ID for builtbyjamie.com"
  type        = string
}

variable "zone_id_dev" {
  description = "Zone ID for builtbyjamie.dev"
  type        = string
}

variable "forward_to" {
  description = "Real mailbox that builtbyjamie.dev email is forwarded to"
  type        = string
  sensitive   = true
}
