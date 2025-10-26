## Declare versions of terraform and provider(s) used in this terraform
terraform {
    required_version = ">=1.12.2"
    required_providers {
        google = {
            source  = "hashicorp/google"
            version = "~> 6.50.0"
        }
    }
}