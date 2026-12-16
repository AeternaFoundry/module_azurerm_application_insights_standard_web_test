variable "application_insights_standard_web_tests" {
  description = <<EOT
Map of application_insights_standard_web_tests, attributes below
Required:
    - application_insights_id
    - geo_locations
    - location
    - name
    - resource_group_name
    - request (block):
        - body (optional)
        - follow_redirects_enabled (optional)
        - header (optional, block):
            - name (required)
            - value (required)
        - http_verb (optional)
        - parse_dependent_requests_enabled (optional)
        - url (required)
Optional:
    - description
    - enabled
    - frequency
    - retry_enabled
    - tags
    - timeout
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - validation_rules (block):
        - content (optional, block):
            - content_match (required)
            - ignore_case (optional)
            - pass_if_text_found (optional)
        - expected_status_code (optional)
        - ssl_cert_remaining_lifetime (optional)
        - ssl_check_enabled (optional)
EOT

  type = map(object({
    application_insights_id = string
    geo_locations           = list(string)
    location                = string
    name                    = string
    resource_group_name     = string
    description             = optional(string)
    enabled                 = optional(bool)
    frequency               = optional(number)
    retry_enabled           = optional(bool)
    tags                    = optional(map(string))
    timeout                 = optional(number)
    request = object({
      body                     = optional(string)
      follow_redirects_enabled = optional(bool)
      header = optional(list(object({
        name  = string
        value = string
      })))
      http_verb                        = optional(string)
      parse_dependent_requests_enabled = optional(bool)
      url                              = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    validation_rules = optional(object({
      content = optional(object({
        content_match      = string
        ignore_case        = optional(bool)
        pass_if_text_found = optional(bool)
      }))
      expected_status_code        = optional(number)
      ssl_cert_remaining_lifetime = optional(number)
      ssl_check_enabled           = optional(bool)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        can(regex("^(/[^/]+/[^/]+)+$", v.application_insights_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        v.frequency == null || (contains([300, 600, 900], v.frequency))
      )
    ])
    error_message = "must be one of: 300, 600, 900"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        v.request.http_verb == null || (contains(["GET", "POST", "PUT", "PATCH", "DELETE", "HEAD", "OPTIONS"], v.request.http_verb))
      )
    ])
    error_message = "must be one of: \"GET\", \"POST\", \"PUT\", \"PATCH\", \"DELETE\", \"HEAD\", \"OPTIONS\""
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        v.request.header == null || alltrue([for item in v.request.header : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        v.request.body == null || (length(v.request.body) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        length(v.request.url) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        v.validation_rules == null || (v.validation_rules.ssl_cert_remaining_lifetime == null || (v.validation_rules.ssl_cert_remaining_lifetime >= 1 && v.validation_rules.ssl_cert_remaining_lifetime <= 365))
      )
    ])
    error_message = "must be between 1 and 365"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        v.validation_rules == null || (v.validation_rules.content == null || (length(v.validation_rules.content.content_match) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        alltrue([for x in v.geo_locations : length(x) > 0])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.application_insights_standard_web_tests : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

