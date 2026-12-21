# Client-side state and plan encryption (OpenTofu only).
# State is encrypted on this machine before it reaches R2, so the bucket,
# Cloudflare, and anyone holding the R2 token see only ciphertext.
#
# The passphrase comes from TF_VAR_state_passphrase and is never committed.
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

    # Migration only: lets OpenTofu read the existing plaintext STATE once.
    # Remove this method and the state fallback block, and set enforced = true
    # on state, after the first encrypted write is confirmed.
    method "unencrypted" "migrate" {}

    state {
      method = method.aes_gcm.state
      fallback {
        method = method.unencrypted.migrate
      }
    }

    # Plans are always encrypted. The cutover migrates the existing state, not
    # saved plans, so no plaintext fallback is needed here. Regenerate any
    # saved plan files after the switch.
    plan {
      method   = method.aes_gcm.state
      enforced = true
    }
  }
}
