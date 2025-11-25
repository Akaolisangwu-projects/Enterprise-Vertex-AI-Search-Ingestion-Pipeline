# security/main.tf

variable "project_id" { type = string }
variable "location"   { type = string }

resource "google_kms_key_ring" "ring" {
  name     = "retail-ring"
  location = var.location
}

resource "google_kms_crypto_key" "cmek" {
  name            = "retail-cmek"
  key_ring        = google_kms_key_ring.ring.id
  rotation_period = "2592000s" # 30 days
  purpose         = "ENCRYPT_DECRYPT"
}

# Project number (used to construct the GCS SA)
data "google_project" "current" {
  project_id = var.project_id
}

# Give the GCS service identity encrypt/decrypt on this key
resource "google_kms_crypto_key_iam_binding" "gcs_on_cmek" {
  crypto_key_id = google_kms_crypto_key.cmek.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  members = [
    "serviceAccount:service-${data.google_project.current.number}@gs-project-accounts.iam.gserviceaccount.com"
  ]
}

output "kms_key_id" {
  value = google_kms_crypto_key.cmek.id
}
