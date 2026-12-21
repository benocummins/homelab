# Remote state in Cloudflare R2 through the S3-compatible backend (#39).
# The bucket name and account endpoint live in a gitignored r2.s3.tfbackend
# file (see r2.s3.tfbackend.example). R2 credentials come from the
# AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY environment variables.
#
#   tofu init -backend-config=r2.s3.tfbackend
terraform {
  backend "s3" {
    key    = "cloudflare/terraform.tfstate"
    region = "auto"

    # R2 is S3-compatible, not AWS: skip the AWS-only checks
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true

    # Locking with a .tflock object, using R2's conditional writes
    use_lockfile = true
  }
}
