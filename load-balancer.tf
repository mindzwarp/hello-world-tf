# Global static IP for the load balancer
resource "google_compute_global_address" "webapp_ip" {
    name = "webapp"
}

resource "google_certificate_manager_certificate" "default" {
  name        = replace(var.ssl_cert_tld, ".", "-")
  description = "The cert used by the load balancer"
  scope       = "DEFAULT"
  labels = {
    env = "couchpoc"
  }
  managed {
    domains = [
      google_certificate_manager_dns_authorization.instance.domain,
      ]
    dns_authorizations = [
      google_certificate_manager_dns_authorization.instance.id,
      ]
  }
}

resource "google_certificate_manager_certificate_map" "default" {
  name        = replace(var.ssl_cert_tld, ".", "-")
  description = "webapp certificate map"
  labels      = {
    "terraform" : true
  }
}

resource "google_certificate_manager_certificate_map_entry" "default" {
  name        = replace(var.ssl_cert_tld, ".", "-")
  description = "webapp certificate map entry"
  map         = google_certificate_manager_certificate_map.default.name
  labels = {
    "terraform" : true
  }
  certificates = [google_certificate_manager_certificate.default.id]
  hostname     = "webapp.${var.ssl_cert_tld}"
}

resource "google_certificate_manager_dns_authorization" "instance" {
  name        = "dns-auth"
  description = "The default dnss"
  domain      = "webapp.${var.ssl_cert_tld}"
}


# HTTPS proxy using the URL map and SSL certificate
resource "google_compute_target_https_proxy" "webapp_https_proxy" {
    name             = "webapp-https-proxy"
    url_map          = google_compute_url_map.webapp_map.self_link
    certificate_map = "//certificatemanager.googleapis.com/${google_certificate_manager_certificate_map.default.id}"
}

# Global backend service named "webapp"
resource "google_compute_backend_service" "webapp" {
    name                  = "webapp"
    protocol              = "HTTP"
    port_name             = "http"
    timeout_sec           = 30
    load_balancing_scheme = "EXTERNAL"
    health_checks         = [google_compute_health_check.webapp.self_link]

    backend {
        group = google_compute_instance_group_manager.webapp.instance_group
    }
#    dynamic "backend" {
#        for_each = var.web_backend_groups
#        content {
#            group            = backend.value
#            balancing_mode   = "UTILIZATION"
#            max_utilization  = 0.8
#            capacity_scaler  = 1
#        }
#    }
}


resource "google_compute_url_map" "webapp_map" {
  name        = "webapp-map"
  description = "Route requests to the appropriate backend service"

  default_service = google_compute_backend_service.webapp.id

  host_rule {
    hosts        = ["webapp.${var.ssl_cert_tld}"]
    path_matcher = "allpaths"
  }

  path_matcher {
    name            = "allpaths"
    default_service = google_compute_backend_service.webapp.id

    path_rule {
      paths   = ["/*"]
      service = google_compute_backend_service.webapp.id
    }
  }
}

# Global forwarding rule to accept HTTPS traffic
resource "google_compute_global_forwarding_rule" "webapp_https" {
    name                  = "webapp-https"
    load_balancing_scheme = "EXTERNAL"
    #ip_address            = google_compute_global_address.webapp_ip.address
    port_range            = "443"
    target                = google_compute_target_https_proxy.webapp_https_proxy.self_link
    ip_protocol           = "TCP"
}