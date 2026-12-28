variable "app_name" {
  type        = string
  description = "The name of the Heroku app for resource names and metric namespaces."
}

variable "app_fqdn" {
  type        = string
  description = "Deprecated and ignored: the module configures no CORS. Remove this argument from module calls."
  default     = null
}

variable "alert_email" {
  type        = string
  description = "The email address to receive CloudWatch alerts."
}

variable "lambda_source_path" {
  type        = string
  description = "Optional path to the Heroku logs Lambda source package directory. Defaults to this module's bundled support/lambda_heroku directory."
  default     = null
}

variable "resource_namespace" {
  type        = string
  description = "Optional namespace for account-scoped AWS resource names. Defaults to null to preserve the legacy un-namespaced names."
  default     = null

  validation {
    condition     = var.resource_namespace == null || trimspace(var.resource_namespace) == "" || can(regex("^[A-Za-z0-9][A-Za-z0-9_-]{0,39}$", var.resource_namespace))
    error_message = "resource_namespace must be 1-40 characters and contain only letters, numbers, underscores, and hyphens."
  }
}

variable "enable_rack_attack_throttle_alert" {
  type        = bool
  description = "Deprecated and ignored: the log metric alarms moved to Grafana, which has no Rack::Attack throttle rule. Remove this argument from module calls."
  default     = false
}

variable "log_metrics_without_alarm" {
  type        = list(string)
  description = "Deprecated and ignored: the log metric alarms moved to Grafana. Remove this argument from module calls."
  default     = []
}

variable "enable_redis_load_avg_alert" {
  type        = bool
  description = "Deprecated and ignored: the Redis load average alarm measured the shared Redis host, not the add-on, and was removed. Remove this argument from module calls."
  default     = false
}

variable "heroku_app_id" {
  type        = string
  description = "The Heroku app ID to attach the log drain to."
}

variable "heroku_app_name" {
  type        = string
  description = "Deprecated and ignored: the Sidekiq queue latency alarm moved to Grafana. Remove this argument from module calls."
  default     = null
}

variable "metrics_app_name" {
  type        = string
  description = "The app's name in its metrics, as Grafana shows it: the App dimension of the metrics the log drain Lambda publishes (Heroku/Router, Heroku/Postgres, Heroku/Redis, Heroku/Dyno, Heroku/App) and the Heroku/<name>/... namespace of the log metric filters. Defaults to app_name; set it to name an app in Grafana without renaming the resources."
  default     = null
}

variable "router_metrics_expected" {
  type        = bool
  description = "Whether the HerokuMetricsMissing alarm sends emails. Set it to false for an app whose domains no longer point to Heroku, as its router then has no requests to log."
  default     = true
}

variable "log_bucket_arn" {
  type        = string
  description = "ARN of the S3 bucket used for raw Heroku log archival."
}

variable "pagerduty_aws_cloudwatch_integration_key" {
  type        = string
  description = "Deprecated and ignored: paging alerts moved to Grafana. Remove this argument from module calls."
  default     = null
  sensitive   = true
}

variable "observability_sink_arns" {
  type        = map(string)
  description = "CloudWatch cross-account observability sink ARNs by region. When the provider region has an entry, this account links its metrics to that sink. Defaults to {}, which creates no link."
  default     = {}
}

variable "redis_metrics_addon_names" {
  type        = list(string)
  description = "Names of the primary Heroku Redis add-ons, e.g. the one holding Sidekiq but not a cache. Their samples are published as Heroku/Redis CloudWatch metrics, billed as two custom metrics per add-on, and only their used_memory_over_limit lines count as UsedMemoryOverLimit. Defaults to [], which publishes and counts none."
  default     = []
}

variable "heroku_logs_retention_in_days" {
  type        = number
  description = "Retention of the Heroku logs in CloudWatch Logs. Firehose archives the raw logs to S3 independently, so a shorter retention only limits how far back Logs Insights can search."
  default     = 60

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.heroku_logs_retention_in_days)
    error_message = "heroku_logs_retention_in_days must be a retention period that CloudWatch Logs supports, such as 14, 30 or 60."
  }
}

variable "lambda_reserved_concurrent_executions" {
  type        = number
  description = "Reserved concurrency of the log drain Lambda. Its Function URL is public and rejects unauthenticated requests only after being invoked, so a limit caps what a flood of requests costs. Set it well above the peak ConcurrentExecutions of the function, since throttled drain requests lose logs. Defaults to -1, which sets no limit."
  default     = -1
}
