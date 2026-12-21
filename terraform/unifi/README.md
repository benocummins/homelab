# terraform/unifi

OpenTofu for the UniFi Cloud Gateway Max. State is stored in Cloudflare R2 (`homelab-tfstate`, key `unifi/terraform.tfstate`) and encrypted client-side before upload.

## Prerequisites
- Credentials in your shell (from an env file outside the repo): `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` (R2 token pair) and `TF_VAR_state_passphrase`, plus the UniFi provider credentials.
- `r2.s3.tfbackend` copied from `r2.s3.tfbackend.example` and filled in (gitignored).

## One-time cutover from local state to R2
Run this ONLY from the workstation that holds the existing local `terraform.tfstate`:
1. `tofu init -migrate-state -backend-config=r2.s3.tfbackend`, and answer `yes` to copy the existing state.
2. `tofu plan` and confirm it reports **no changes**. Do not apply anything until it does.
3. After the first encrypted write is confirmed, remove the `unencrypted` method and the `fallback` block under `state` in `encryption.tf`, and set `enforced = true` on `state`.
4. Regenerate any saved plan files; plans are always encrypted.

## Routine use (after the cutover)
1. `tofu init -backend-config=r2.s3.tfbackend`
2. `tofu plan`, review, then `tofu apply`.

Never run the routine init against an empty R2 key as a substitute for the migration: the plan would try to recreate existing resources.
