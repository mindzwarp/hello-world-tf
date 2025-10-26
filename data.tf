# lookup pertinent project info that can be used elsewhere
data "google_project" "project" {}

# lookup the OS disk image
data "google_compute_image" "os" {
    family  = "ubuntu-minimal-2404-lts-amd64"
    project = "ubuntu-os-cloud"
}

# retrieve the secret value from Secret Manager - this is the mysql password that was manually added to secret manager
data "google_secret_manager_regional_secret_version" "mysql_password" {
  secret   = "mysql-database-password"
  location = var.gcp_region
}