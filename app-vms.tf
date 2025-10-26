resource "google_compute_instance_template" "webapp" {
    name_prefix          = "${var.vpc_name}-${var.gcp_region}-webapp"
    description          = "The instance template used to spin up webapp instances"
    instance_description = "A compute instance running the webapp"
    machine_type         = var.app_vm_instance_type
    region               = var.gcp_region
    project              = var.gcp_project


    # Add some labels so we remember what this is for in 5 years lol
    labels = {
        environment = "couch_poc"
        maintainer  = "brett_schnese"
    }

    metadata_startup_script = templatefile("user_data/webapp.tftpl", {
        name           = "webapp"
        mysql_host     = google_sql_database_instance.instance.private_ip_address
        mysql_user     = "webapp_user"
        mysql_password = data.google_secret_manager_regional_secret_version.mysql_password.secret_data
        mysql_db       = google_sql_database.webapp_database.name
    })

    disk {
        source_image = data.google_compute_image.os.self_link
        auto_delete  = true
        boot         = true
        disk_size_gb = 10
        disk_type    = "pd-balanced"
        mode         = "READ_WRITE"
    }

    scheduling {
        automatic_restart   = true
        on_host_maintenance = "MIGRATE"
        preemptible         = false
    }

    network_interface {
        subnetwork = var.subnets[2].subnet_name
    }

    lifecycle {
        create_before_destroy = true
    }
}

resource "google_compute_health_check" "webapp" {
    name                = "webapp-hc"
    check_interval_sec  = 30
    timeout_sec         = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3

    tcp_health_check {
      port = "8080"
    }
}

resource "google_compute_instance_group_manager" "webapp" {
    name               = "webapp"
    description        = "The instance group manager for webapp VMs"
    base_instance_name = "${var.gcp_project}-webapp"
    zone               = "${var.gcp_region}-a"
    target_size        = 1
    
    named_port {
        name = "http"
        port = 8080
    }

    auto_healing_policies {
        health_check      = google_compute_health_check.webapp.id
        initial_delay_sec = 300
    }

    version {
        instance_template = google_compute_instance_template.webapp.self_link
    }
}

resource "google_compute_autoscaler" "default" {
  name   = "webapp-autoscaler"
  zone   = "${var.gcp_region}-a"
  target = google_compute_instance_group_manager.webapp.id

  autoscaling_policy {
    max_replicas    = var.autoscaler_app_max
    min_replicas    = var.autoscaler_app_min
    cooldown_period = 90

    cpu_utilization {
      target = 0.60
    }
  }
}
