### Create a regional firewall policy and attach it to networks
resource "google_network_security_address_group" "gcp_healthcheck_sources" {
    name        = "gcp-healthcheck-address-group"
    parent      = "projects/${data.google_project.project.name}"
    description = "Allows for heatchecks to be performed against resources"
    location    = var.gcp_region
    items       = var.gcp_hc_cidrs
    type        = "IPV4"
    capacity    = 4
}

resource "google_service_account" "firewall_sa" {
    project      = var.gcp_project
    account_id   = "regional-firewall-svc-account"
    display_name = "Regional firewall insights policy SA"
}

## Generat a random short hash used in the next resource naming convention
resource "random_string" "random" {
    length  = 6
    special = false
    lower   = true
    upper   = false
}

## Call the firewall module maintained by google
module "network_firewall_policy" {
    source  = "terraform-google-modules/network/google//modules/network-firewall-policy"
    version = "~> 9.0"

    project_id    = data.google_project.project.id
    policy_name   = "${var.gcp_region}-firewall-policy-${random_string.random.result}"
    policy_region = var.gcp_region
    description   = "The firewall policy applied to all subnets in the VPC"
    target_vpcs   = [
        "projects/${data.google_project.project.name}/global/networks/${var.vpc_name}",
    ]
    
    rules = [
        # This rule allows inbound web traffic from the world to the app & web subnets.  Since we're not running nginx etc we need to pass traffic directly to the app servers.
        {
            priority    = 100
            direction   = "INGRESS"
            action      = "allow"
            rule_name   = "allow-https-from-world"
            description = "Allow web traffic inbound"

            match = {
                src_ip_ranges = ["0.0.0.0/0"]
                dest_ip_ranges = [
                    for subnet in var.subnets :
                    subnet.subnet_ip
                    if subnet.subnet_name == "app" || subnet.subnet_name == "web" # we are not running webservers in the web subnet so allowing direct access to the app from the LB
                ]
                layer_4_configs = [
                    {
                        ip_protocol = "tcp"
                        ports       = ["80", "443", "8080"]
                    },
                ]
            }
        },
        # This record is unused as we're not running any servers in the web subnet that would pass traffic to the app subnet
        {
            priority    = 200
            direction   = "INGRESS"
            action      = "allow"
            rule_name   = "allow-web-to-apps"
            description = "Allow web subnet VMS to communication with app subnet VMs on port 8080 default springboot"

            match = {
                src_ip_ranges = [
                    for subnet in var.subnets :
                    subnet.subnet_ip
                    if subnet.subnet_name == "web"
                ]
                dest_ip_ranges = [
                    for subnet in var.subnets :
                    subnet.subnet_ip
                    if subnet.subnet_name == "app"
                ]
                layer_4_configs = [
                    {
                        ip_protocol = "tcp"
                        ports       = ["8080"]
                    },
                ]
            }
        },
        # This rule is unused as we're using a managed mysql instance
        {
            priority    = 201
            direction   = "INGRESS"
            action      = "allow"
            rule_name   = "allow-app-to-db"
            description = "Allow app subnet VMS to communication with db subnet VMs on port 3306 myslq"

            match = {
                src_ip_ranges = [
                    for subnet in var.subnets :
                    subnet.subnet_ip
                    if subnet.subnet_name == "app"
                ]
                dest_ip_ranges = [
                    for subnet in var.subnets :
                    subnet.subnet_ip
                    if subnet.subnet_name == "db"
                ]
                layer_4_configs = [
                    {
                        ip_protocol = "tcp"
                        ports       = ["3306"]
                    },
                ]
            }
        },
        {
            priority    = 1000
            direction   = "INGRESS"
            action      = "allow"
            rule_name   = "allow-iap-browser-ssh-access"
            description = "Allow IAP borwser based ssh access to VMS in all subnets"

            match = {
                src_ip_ranges   = ["${var.gcp_iap_ssh_range}"]
                layer_4_configs = [
                    {
                        ip_protocol = "tcp"
                        ports       = ["22"]
                    },
                ]
            }
        },
        {
            priority       = 101
            direction      = "EGRESS"
            action         = "allow"
            rule_name      = "allow-all-outbound"
            description    = "Allow IAP borwser based ssh access to VMS in all subnets"
            enable_logging = false
            match = {
                dest_ip_ranges   = ["0.0.0.0/0"]
                layer_4_configs = [
                    {
                        ip_protocol = "all"
                    }
                ]
            }
        },                   
    ]

    depends_on = [
        module.vpc.network_name,
    ]
}