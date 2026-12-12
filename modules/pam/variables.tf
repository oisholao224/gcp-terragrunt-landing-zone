variable "project_id" {
  description = "Project the entitlements grant access to."
  type        = string
}

variable "region" {
  description = "Unused; kept for a uniform module interface."
  type        = string
}

variable "name_prefix" {
  description = "Unused; kept for a uniform module interface."
  type        = string
}

variable "entitlements" {
  description = <<-EOT
    Entitlement ID => settings. Each entitlement grants a set of roles for at most
    max_request_duration to eligible principals, optionally behind manual approval.
  EOT
  type = map(object({
    max_request_duration  = string
    eligible_principals   = list(string)
    require_justification = optional(bool, true)
    roles = list(object({
      role                 = string
      condition_expression = optional(string)
    }))
    approvers                      = optional(list(string), [])
    approvals_needed               = optional(number, 1)
    require_approver_justification = optional(bool, true)
    notification_emails            = optional(list(string), [])
  }))

  validation {
    condition = alltrue([
      for e in values(var.entitlements) : can(regex("^[0-9]+s$", e.max_request_duration))
    ])
    error_message = "max_request_duration must be expressed in seconds, e.g. \"3600s\"."
  }
}
