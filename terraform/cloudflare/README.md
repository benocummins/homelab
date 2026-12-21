# terraform/cloudflare

OpenTofu for two Cloudflare zones: Proton Mail DNS on builtbyjamie.com and Email Routing on builtbyjamie.dev. State lives in R2 (`homelab-tfstate`) with client-side encryption.

## Setup
1. Put credentials in an env file outside the repo and `source` it: `CLOUDFLARE_API_TOKEN` (DNS + email routing token), `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` (R2 token pair), `TF_VAR_state_passphrase`, `TF_VAR_forward_to`.
2. Copy `terraform.tfvars.example` to `terraform.tfvars` and `r2.s3.tfbackend.example` to `r2.s3.tfbackend`, then fill them in. Both are gitignored.
3. `tofu init -backend-config=r2.s3.tfbackend`

## First-time apply (email forwarding needs a verified address)
Cloudflare rejects the forwarding rule until the destination address is verified, so bootstrap in two steps:
1. `tofu apply -target=cloudflare_email_routing_address.me`
2. Click the verification link Cloudflare emails to the forwarding address.
3. `tofu plan`, review, then `tofu apply`.

## Imports
`imports.tf` adopts two records that existed before this code (`*.grid` and the Proton verification TXT). Once applied, the import blocks can be removed.
