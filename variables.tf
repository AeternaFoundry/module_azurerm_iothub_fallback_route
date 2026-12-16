variable "iothub_fallback_routes" {
  description = <<EOT
Map of iothub_fallback_routes, attributes below
Required:
    - enabled
    - endpoint_names
    - iothub_name
    - resource_group_name
Optional:
    - condition
    - source
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    enabled             = bool
    endpoint_names      = list(string)
    iothub_name         = string
    resource_group_name = string
    condition           = optional(string)
    source              = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.iothub_fallback_routes : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_fallback_routes : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_fallback_routes : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_fallback_routes : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_fallback_routes : (
        can(regex("^[0-9a-zA-Z-]{1,}$", v.iothub_name))
      )
    ])
    error_message = "[from validate.IoTHubName: must match ^[0-9a-zA-Z-]{1,}$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_fallback_routes : (
        v.source == null || (contains(["DeviceConnectionStateEvents", "DeviceJobLifecycleEvents", "DeviceLifecycleEvents", "DeviceMessages", "DigitalTwinChangeEvents", "Invalid", "TwinChangeEvents"], v.source))
      )
    ])
    error_message = "must be one of: \"DeviceConnectionStateEvents\", \"DeviceJobLifecycleEvents\", \"DeviceLifecycleEvents\", \"DeviceMessages\", \"DigitalTwinChangeEvents\", \"Invalid\", \"TwinChangeEvents\""
  }
  # Note: 1 additional provider-side validator is enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

