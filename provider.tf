## Information about the provider(s) used in this terraform
provider "google" {
    project = var.gcp_project
    region  = var.gcp_region
    # add this lable to all applicable resources by default
    default_labels = {
        terraform = "hello-world-tf"
    }
}

provider "google-beta" {
    region = var.gcp_region
    zone   = "${var.gcp_region}-a"
}