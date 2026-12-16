terraform {
  required_version = "~> 1.13"

  required_providers {
    unifi = {
      source  = "ubiquiti-community/unifi"
      version = "~> 0.64.0"
    }
  }
}
