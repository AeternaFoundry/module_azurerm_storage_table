variable "storage_tables" {
  description = <<EOT
Map of storage_tables, attributes below
Required:
    - name
    - storage_account_id
Optional:
    - acl (block):
        - access_policy (optional, block):
            - expiry (required)
            - permissions (required)
            - start (required)
        - id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name               = string
    storage_account_id = string
    acl = optional(list(object({
      access_policy = optional(list(object({
        expiry      = string
        permissions = string
        start       = string
      })))
      id = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.storage_tables : (
        (can(regex("^[A-Za-z][A-Za-z0-9]{2,62}$", v.name)))
      )
    ])
    error_message = "all of: cannot begin with a numeric character, only alphanumeric characters are allowed and must be between 3 and 63 characters long (1 further check(s) enforced by the provider, not mirrored here)"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_tables : (
        v.acl == null || alltrue([for item in v.acl : (length(item.id) >= 1 && length(item.id) <= 64)])
      )
    ])
    error_message = "must be between 1 and 64 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_tables : (
        v.acl == null || alltrue([for item in v.acl : (item.access_policy == null || alltrue([for item in item.access_policy : (length(item.start) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_tables : (
        v.acl == null || alltrue([for item in v.acl : (item.access_policy == null || alltrue([for item in item.access_policy : (length(item.expiry) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_tables : (
        v.acl == null || alltrue([for item in v.acl : (item.access_policy == null || alltrue([for item in item.access_policy : (length(item.permissions) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

