variable "project_id" { type = string }

resource "google_service_account" "run_jobs" {
  account_id   = "run-jobs-sa"
  display_name = "Cloud Run Jobs SA"
}


locals {
  run_job_roles = [
    "roles/logging.logWriter",
    "roles/storage.objectAdmin",
    "roles/pubsub.publisher",
    "roles/secretmanager.secretAccessor",
    "roles/artifactregistry.reader",
    "roles/discoveryengine.admin"
  ]
}

resource "google_project_iam_member" "run_job_bindings" {
  for_each = toset(local.run_job_roles)
  project  = var.project_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.run_jobs.email}"
}

output "run_sa_email" {
  value = google_service_account.run_jobs.email
}
