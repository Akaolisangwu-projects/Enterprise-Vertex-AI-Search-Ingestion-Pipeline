package terraform.security

deny[msg] {
  input.resource_type == "google_storage_bucket"
  not input.values.uniform_bucket_level_access
  msg = "Bucket must enable uniform access"
}
