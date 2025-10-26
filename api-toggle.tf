## Enable required GCP APIs that are used by this terraform
resource "google_project_service" "gcp_required_services" {
    for_each = toset(var.gcp_api_list)
    project  = data.google_project.project.id
    service  = each.key
}