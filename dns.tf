resource "google_dns_managed_zone" "root" {
    name        = replace(var.ssl_cert_tld, ".", "-")
    dns_name    = "${var.ssl_cert_tld}."
    description = "Public DNS zone"

    visibility = "public"
}

resource "google_dns_record_set" "webapp_a_record" {
    name         = "webapp.${var.ssl_cert_tld}."
    type         = "A"
    ttl          = 300
    managed_zone = google_dns_managed_zone.root.name

    rrdatas = [google_compute_global_forwarding_rule.webapp_https.ip_address]
}

resource "google_dns_record_set" "webapp_acme_challenge" {
  name         = google_certificate_manager_dns_authorization.instance.dns_resource_record.0.name
  type         = google_certificate_manager_dns_authorization.instance.dns_resource_record.0.type
  ttl          = 300
  managed_zone = google_dns_managed_zone.root.name

  rrdatas = [google_certificate_manager_dns_authorization.instance.dns_resource_record.0.data]
}   