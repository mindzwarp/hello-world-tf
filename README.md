## Hello World!

This repo is a PoC that GCP assets can be managed in terraform!  Brett put this together in a few hours.

This terraform sets up some basic resources with terraform in GCP.  It utilizes `terraform workspaces` and `tfvars` which allows for different values to be used in resource creation, in different regions.  This is helpful as sometimes a particular resource (e.g. VM instance type) is not available in a particular region.  This setup allows for the use of overrides of default vaules when provisioning resources.

Terraform state is stored remotely, in a GCP bucket.

### Prereqs

You must create a secret in GCP secret manager called `mysql-database-password` and it's value will be used to set the mysql user's password, and injected into the metadata script that creates the little flask app with mysql connectivity.

### Usage

```bash
terraform init
terraform workspace select <gcp_region_here>
terraform plan -var-file=Variables-<gcp_region_here>.tfvars
terraform apply -var-file=Variables-<gcp_region_here>.tfvars
```

### Resources created

1. An instance group of VMs (default is single VM) running a small flask application which is created via metadata startup script.
2. A VPC with multiple subnets (only really using 1 of them), and a private service connect peering so we can connect to cloud-sql instances over private IPs.
3. A Cloud Router which would contain BGP configurations if we decided to setup an interconnect or VPN tunnel to this VPC.
4. A firewall policy attached to each subnet that has various rules allowing traffic securely
5. All resources needed to utilize IAP ssh access to VMs
6. A layer 7 application load balancer that proxies traffic to the flask app runnin on app VMs.
7. All resources needed to get a Google managed SSL certificate issued and attached to the layer 7 LB.
8. A fully managed DNS zone, where an A record of the LB external IP address is managed (as well as necessary _acme-challenge records for SSL cert issuance).
9. A mysql database instance running the specified version of mysqld, and a user that can access the database.
10. Logic that enable all required GCP APIs needed to provision resources.