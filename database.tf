resource "google_sql_database" "webapp_database" {
  name     = "webapp-database"
  instance = google_sql_database_instance.instance.name
}

resource "random_id" "db_name_suffix" {
  byte_length = 4
}

resource "google_sql_database_instance" "instance" {
  provider = google-beta

  name             = "${var.gcp_project}-${random_id.db_name_suffix.hex}"
  project          = var.gcp_project
  region           = var.gcp_region
  database_version = "MYSQL_5_7"

  settings {
    tier = "db-f1-micro"
    ip_configuration {
      ipv4_enabled                                  = false
      private_network                               = google_compute_global_address.private_ip_address.network
    }
  }
}

resource "google_sql_user" "webapp_user" {
  name     = "webapp_user"
  instance = google_sql_database_instance.instance.name
  password = data.google_secret_manager_regional_secret_version.mysql_password.secret_data
}