# Client-side state and plan encryption (OpenTofu only).
# State is encrypted on this machine before it reaches R2, so the bucket,
# Cloudflare, and anyone holding the R2 token see only ciphertext.
#
# The passphrase comes from TF_VAR_state_passphrase and is never committed.
# This is a brand-new state, so there is no plaintext fallback (unlike unifi).
variable "state_passphrase" {
  description = "Passphrase for state and plan encryption (at least 16 characters)"
  type        = string
  sensitive   = true

  # Ephemeral values are never written to saved plans, so the passphrase
  # cannot leak through a plan file or its JSON export. The encryption block
  # is allowed to read ephemeral inputs.
  ephemeral = true
}

terraform {
  encryption {
    key_provider "pbkdf2" "state" {
      passphrase = var.state_passphrase
    }

    method "aes_gcm" "state" {
      keys = key_provider.pbkdf2.state
    }

    state {
      method   = method.aes_gcm.state
      enforced = true
    }

    plan {
      method   = method.aes_gcm.state
      enforced = true
    }
  }
}
