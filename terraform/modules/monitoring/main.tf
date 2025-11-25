variable "project_id" { type = string }
variable "location"   { type = string }
variable "ui_host"    { type = string }

# Uptime check (HTTP) on UI host
resource "google_monitoring_uptime_check_config" "ui" {
  display_name = "Retail Search UI"
  timeout      = "10s"
  period       = "60s"

  monitored_resource {
    type = "uptime_url"
    labels = {
      project_id = var.project_id
      host       = var.ui_host
    }
  }

  http_check {
    path = "/"
    port = 443
    use_ssl = true
  }
}

# alert policy on uptime failures
resource "google_monitoring_alert_policy" "ui_down" {
  display_name = "UI Availability Below SLO"
  combiner     = "OR"

  conditions {
    display_name = "Uptime check failed"
    condition_threshold {
      filter          = "metric.type=\"monitoring.googleapis.com/uptime_check/check_passed\" resource.type=\"uptime_url\""
      threshold_value = 1
      comparison      = "COMPARISON_LT"
      duration        = "300s"
      trigger { count = 1 }
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_NEXT_OLDER"
      }
    }
  }

  notification_channels = [] # add channels later
  enabled               = true
}
