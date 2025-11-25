terraform {
  required_providers {
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 5.40"
    }
  }
}

variable "project_id"    { type = string }
variable "location"      { type = string }   # "global"
variable "data_store_id" { type = string }   # RFC1035 id

resource "google_discovery_engine_data_store" "ds" {
  project       = var.project_id
  location      = var.location
  data_store_id = var.data_store_id

  display_name      = "Retail Enterprise Search"
  industry_vertical = "GENERIC"
  solution_types    = ["SOLUTION_TYPE_SEARCH"]
  content_config    = "NO_CONTENT"

  lifecycle {
    prevent_destroy = true
  }
}


output "data_store_id" {
  value = google_discovery_engine_data_store.ds.data_store_id
}
