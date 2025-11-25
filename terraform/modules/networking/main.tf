variable "project_id"      { type = string }
variable "region"          { type = string }
variable "vpc_name"        { type = string }
variable "subnet_cidr"     { type = string }
variable "connector_name"  { type = string }
variable "connector_cidr"  { type = string }

resource "google_compute_network" "vpc" {
  name                    = var.vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  name          = "${var.vpc_name}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.vpc.id
  private_ip_google_access = true
}

# Serverless VPC Access connector for Cloud Run Jobs
resource "google_vpc_access_connector" "svpc" {
  name          = var.connector_name
  network       = google_compute_network.vpc.name
  region        = var.region
  ip_cidr_range = var.connector_cidr
}

output "vpc_id" {
  value = google_compute_network.vpc.id
}

output "subnet_id" {
  value = google_compute_subnetwork.subnet.id
}

output "serverless_vpc_connector" {
  value = "projects/${var.project_id}/locations/${var.region}/connectors/${google_vpc_access_connector.svpc.name}"
}
