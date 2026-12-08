variable "node_name" {
  description = "Proxmox node the bridges belong to"
  type        = string
}

variable "bridges" {
  description = "Linux bridges, keyed by interface name"
  type = map(object({
    ports      = list(string)
    address    = optional(string) # CIDR
    gateway    = optional(string)
    vlan_aware = optional(bool)
    vids       = optional(string)
  }))
}
