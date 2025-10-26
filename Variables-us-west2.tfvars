gcp_region             = "us-west2"
vpc_name               = "couch"
app_vm_instance_type   = "e2-micro" # overriding the default - just an example ;)
ssl_cert_tld           = "schnese.net"
psc_ip_address         = "10.0.0.10"
autoscaler_app_min     = 1
autoscaler_app_max     = 3

subnets = [
  # Things like bastion host or tiny-proxy (used to gke api access) belong in this subnet
  {
    description           = "Utility hosts run in this subnet"
    subnet_flow_logs      = "false"
    subnet_ip             = "10.0.2.0/23"
    subnet_name           = "utility"
    subnet_private_access = "true"
    subnet_region         = "us-west2"
    purpose               = "PRIVATE"
  },
  # DMZ hosts (nginx, haproxy) go here
  {
    description           = "DMZ hosts run in this subnet"
    subnet_flow_logs      = "false"
    subnet_ip             = "10.0.4.0/23"
    subnet_name           = "web"
    subnet_private_access = "true"
    subnet_region         = "us-west2"
    purpose               = "PRIVATE"
  },
  # Application hosts go here
  {
    description           = "Application hosts run in this subnet"
    subnet_flow_logs      = "false"
    subnet_ip             = "10.0.8.0/21"
    subnet_name           = "app"
    subnet_private_access = "true"
    subnet_region         = "us-west2"
    purpose               = "PRIVATE"
  },
  # Self managed database VMs go here
  {
    description           = "Database hosts run in this subnet"
    subnet_flow_logs      = "false"
    subnet_ip             = "10.0.16.0/21"
    subnet_name           = "db"
    subnet_private_access = "true"
    subnet_region         = "us-west2"
    purpose               = "PRIVATE"
  },
  # GKE nodes go here
  {
    description           = "GKE hosts run in this subnet"
    subnet_flow_logs      = "false"
    subnet_ip             = "10.0.32.0/22"
    subnet_name           = "gke-nodes"
    subnet_private_access = "true"
    subnet_region         = "us-west2"
    purpose               = "PRIVATE"
  },
  # Managed application proxies go here
  {
    description           = "load-balancer hosts run in this subnet"
    subnet_flow_logs      = "false"
    subnet_ip             = "10.0.250.0/24"
    subnet_name           = "proxy-subnet-active"
    subnet_private_access = "false"
    subnet_region         = "us-west2"
    purpose               = "REGIONAL_MANAGED_PROXY"
    role                  = "ACTIVE"
  },
  # Backup managed application proxies go here
  {
    description           = "load-balancer hosts run in this subnet"
    subnet_flow_logs      = "false"
    subnet_ip             = "10.0.251.0/24"
    subnet_name           = "proxy-subnet-backup"
    subnet_private_access = "false"
    subnet_region         = "us-west2"
    purpose               = "REGIONAL_MANAGED_PROXY"
    role                  = "BACKUP"
  },
]

secondary_ranges = {
  "gke-nodes-subnet" = [
    {
      range_name    = "gke-pods"
      ip_cidr_range = "10.0.64.0/20"
    },
    {
      range_name    = "gke-services"
      ip_cidr_range = "10.0.96.0/21"
    }
  ]
}
