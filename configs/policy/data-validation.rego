package ingestion.validate

deny[msg] {
  input.content == ""
  msg = "Document content cannot be empty"
}

deny[msg] {
  input.source not in {"jira","confluence","bitbucket","nero"}
  msg = sprintf("Unauthorized source: %v", [input.source])
}
