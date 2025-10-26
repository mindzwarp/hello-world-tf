## Where terraform state is stored - used a prefix if you want to store multiple state files in the same bucket
terraform {
  backend "gcs" {
    bucket = "bretts-awesome-terraform"
    prefix = "couch/state"
  }
}