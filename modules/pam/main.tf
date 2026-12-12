# Just-in-time privileged access with GCP Privileged Access Manager (PAM).
# Nobody holds standing admin roles; engineers request time-boxed elevation,
# optionally approved by a second person, and every grant is audit-logged.

resource "google_privileged_access_manager_entitlement" "this" {
  for_each = var.entitlements

  entitlement_id       = each.key
  location             = "global"
  parent               = "projects/${var.project_id}"
  max_request_duration = each.value.max_request_duration

  eligible_users {
    principals = each.value.eligible_principals
  }

  requester_justification_config {
    dynamic "unstructured" {
      for_each = each.value.require_justification ? [1] : []
      content {}
    }
    dynamic "not_mandatory" {
      for_each = each.value.require_justification ? [] : [1]
      content {}
    }
  }

  privileged_access {
    gcp_iam_access {
      resource      = "//cloudresourcemanager.googleapis.com/projects/${var.project_id}"
      resource_type = "cloudresourcemanager.googleapis.com/Project"

      dynamic "role_bindings" {
        for_each = each.value.roles
        content {
          role                 = role_bindings.value.role
          condition_expression = role_bindings.value.condition_expression
        }
      }
    }
  }

  dynamic "approval_workflow" {
    for_each = length(each.value.approvers) > 0 ? [1] : []
    content {
      manual_approvals {
        require_approver_justification = each.value.require_approver_justification
        steps {
          approvals_needed = each.value.approvals_needed
          approvers {
            principals = each.value.approvers
          }
        }
      }
    }
  }

  dynamic "additional_notification_targets" {
    for_each = length(each.value.notification_emails) > 0 ? [1] : []
    content {
      admin_email_recipients = each.value.notification_emails
    }
  }
}
