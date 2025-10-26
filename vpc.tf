## Call the google maintained vpc module to provision resources
module "vpc" {
    source = "terraform-google-modules/network/google"
    version = "~> 9.1"

    project_id   = var.gcp_project
    network_name = var.vpc_name
    routing_mode = var.routing_model
    mtu          = var.mtu

    subnets          = var.subnets
    secondary_ranges = var.secondary_ranges
}
