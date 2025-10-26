## Define variables used in this terraform
variable "gcp_region" {
    nullable    = false
    type        = string
    description = "The GCP region where resources will be provisioned"
}

variable "gcp_project" {
    nullable    = false
    type        = string
    default     = "couch-poc"
    description = "The name of the project where assets will be provisioned"
}

variable "gcp_api_list" {
    nullable    = false
    type        = list(string)
    default     = [
        "analyticshub.googleapis.com",
        "certificatemanager.googleapis.com",
        "cloudapis.googleapis.com",
        "cloudasset.googleapis.com",
        "compute.googleapis.com",
        "dataplex.googleapis.com",
        "datastore.googleapis.com",
        "dns.googleapis.com",
        "file.googleapis.com",
        "firewallinsights.googleapis.com",
        "iam.googleapis.com",
        "iamcredentials.googleapis.com",
        "logging.googleapis.com",
        "monitoring.googleapis.com",
        "networksecurity.googleapis.com",
        "oslogin.googleapis.com",
        "servicemanagement.googleapis.com",
        "servicenetworking.googleapis.com",
        "serviceusage.googleapis.com",
        "sql-component.googleapis.com",
        "storage.googleapis.com",
        "storage-api.googleapis.com"
    ]
    description = "Google service APIs that need to be enabled in order to use this terraform"
}

variable "gcp_hc_cidrs" {
    type = list(string)
    default = [
        "35.191.0.0/16",
        "130.211.0.0/22",
        "209.85.152.0/22",
        "209.85.204.0/22"
    ]
    description = "Google performs health checks of services from these source IPs"
}

variable "gcp_iap_ssh_range" {
    type        = string
    default     = "35.235.240.0/20"
    description = "The GCP subnet that is the source of IAP ssh login traffic"
}

variable "vpc_name" {
    nullable    = false
    type        = string
    description = "The name of the VPC where network resources will be created"
}

variable "routing_model" {
    type        = string
    default     = "REGIONAL"
    description = "Enable regional routing as we'll only be using one GCP region for deploying resources"
}

variable "mtu" {
    type        = number
    default     = 1460
    description = "The MTU of the subnets being provisioned"
}

variable "subnets" {
    type = list(object({
        subnet_name           = string
        subnet_ip             = string
        subnet_region         = string
        subnet_private_access = string
        subnet_flow_logs      = string
        description           = optional(string)
        purpose               = optional(string)
        role                  = optional(string)
    }))
    default     = null
    description = "Information for each subnet that will be created in the VPC"
}

variable "secondary_ranges" {
    type = map(list(object({
        range_name    = string
        ip_cidr_range = string
    })))
    default     = null
    description = "The secondary IP range to setup for possible, future GKE clusters service and pod ranges"
}

variable "ssl_cert_tld" {
    type        = string
    description = "The top level domain to be used in the SSL certificate issued for the nginx instance"
}

variable "app_vm_instance_type" {
    type        = string
    default     = "e2-medium"
    description = "The GCP instance type to be used for application VMs"
}

variable "psc_ip_address" {
    type        = string
    description = "The private service connect IP address to be used by the SQL instance"
}

variable "web_backend_groups" {
    type        = list(string)
    description = "List of instance group self_links (zonal IGs) or NEG self_links to use as backends. Each backend must expose a named port 'http' if using instance groups."
    default     = []
}

variable "autoscaler_app_min" {
    type        = number
    default     = 1
    description = "The minimum number of instances in the app instance group autoscaler"
  
}

variable "autoscaler_app_max" {
    type        = number
    default     = 3
    description = "The maximum number of instances in the app instance group autoscaler"
  
}