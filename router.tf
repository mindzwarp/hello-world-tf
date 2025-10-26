## Call the google maintained module to provision a cloud-router
module "cloud_router" {
    source  = "terraform-google-modules/cloud-router/google"
    version = "~> 6.0"

    name    = "${var.vpc_name}-cloud-router"
    project = data.google_project.project.name
    network = module.vpc.network_self_link
    region  = var.gcp_region

    nats = [
      {
        name                               = "${var.vpc_name}-nat-gateway"
        source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
      }
    ]
}