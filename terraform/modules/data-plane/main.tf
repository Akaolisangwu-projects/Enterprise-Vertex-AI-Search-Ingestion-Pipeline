
# modules/data-plane/main.tf


variable "project_id"    { type = string }
variable "location"      { type = string }   # e.g., "us-central1"
variable "kms_key_id"    { type = string }
variable "run_sa_email"  { type = string }
variable "ar_repo_name"  { type = string }
variable "vpc_connector" { type = string }

# Map of connectors - image + secret + filename + optional seed data
variable "connectors" {
  type = map(object({
    image               = string              # e.g., us-central1-docker.pkg.dev/PROJ/connectors/jira-pull:latest
    config_secret_id    = string              # Secret name only 
    config_filename     = string              # e.g. "jira.yaml"
    initial_secret_data = optional(string)    # optional seed content
  }))
}

# Storage (CMEK)
resource "google_storage_bucket" "raw" {
  name                        = "${var.project_id}-raw"
  location                    = var.location
  storage_class               = "STANDARD"
  force_destroy               = true
  uniform_bucket_level_access = true

  encryption { default_kms_key_name = var.kms_key_id }

  lifecycle_rule {
    action    { type = "Delete" }
    condition { age  = 7 }
  }
}

resource "google_storage_bucket" "processed" {
  name                        = "${var.project_id}-processed"
  location                    = var.location
  storage_class               = "STANDARD"
  force_destroy               = true
  uniform_bucket_level_access = true

  encryption { default_kms_key_name = var.kms_key_id }

  lifecycle_rule {
    action    { type = "Delete" }
    condition { age  = 30 }
  }
}

#  Artifact Registry 
resource "google_artifact_registry_repository" "repo" {
  location      = var.location
  repository_id = var.ar_repo_name
  format        = "DOCKER"
  description   = "Connector images"
}

# Pub/Sub (optional) 
resource "google_pubsub_topic" "ingest" {
  name = "retail-ingest"
  message_storage_policy { allowed_persistence_regions = [var.location] }
}

# modules/data-plane/main.tf (only the Secret portion shown)

# one secret per connector
resource "google_secret_manager_secret" "connector" {
  for_each = var.connectors

  secret_id = each.value.config_secret_id
  replication {
    user_managed {
      replicas { location = var.location }
    }
  }
}

# create an initial version when initial_secret_data is provided
resource "google_secret_manager_secret_version" "seed" {
  for_each = {
    for k, v in var.connectors : k => v
    if v.initial_secret_data != null
  }

  secret      = google_secret_manager_secret.connector[each.key].id
  secret_data = each.value.initial_secret_data
}

# allow Cloud Run SA to read each secret
resource "google_secret_manager_secret_iam_member" "run_can_read_secret" {
  for_each = var.connectors

  secret_id = google_secret_manager_secret.connector[each.key].id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${var.run_sa_email}"
}


#  Cloud Run Jobs (one per connector) 
resource "google_cloud_run_v2_job" "connector" {
  for_each = var.connectors

  name     = "connector-${each.key}"    # e.g., connector-jira
  location = var.location

  template {
    template {
      service_account = var.run_sa_email

      containers {
        image = each.value.image

        env {
          name  = "CONFIG_PATH"
          value = "/config/${each.value.config_filename}"
        }

        volume_mounts {
          name       = "config"
          mount_path = "/config"
        }
      }

      vpc_access {
        connector = var.vpc_connector
        egress    = "PRIVATE_RANGES_ONLY"
      }

      volumes {
        name = "config"
        secret {
          # Cloud Run expects the secret *name*, not the full resource path
          secret = google_secret_manager_secret.connector[each.key].secret_id
          items {
            version = "latest"
            path    = each.value.config_filename
          }
        }
      }
    }
  }
}

output "raw_bucket"       { value = google_storage_bucket.raw.name }
output "processed_bucket" { value = google_storage_bucket.processed.name }
output "ar_repo"          { value = google_artifact_registry_repository.repo.repository_id }
output "run_job_names"    { value = [for _, j in google_cloud_run_v2_job.connector : j.name] }
