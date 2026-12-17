variable "lan_device" {
  description = "Physical device that carries the LAN and the VLANs"
  type        = string
}

variable "vlans" {
  description = "VLAN interfaces"
  type = map(object({
    description = string
    device      = string
    tag         = number
  }))
}

variable "firewall_aliases" {
  description = "Firewall aliases, keyed by alias name"
  type = map(object({
    type        = string
    content     = set(string)
    description = optional(string)
  }))
  default = {}
}

variable "firewall_rules" {
  description = "Inbound filter rules"
  type = map(object({
    interface        = string
    sequence         = number
    description      = optional(string)
    action           = optional(string, "pass")
    ip_protocol      = optional(string, "inet")
    protocol         = optional(string, "any")
    source_net       = optional(string) # defaults to the interface's network
    destination_net  = optional(string, "any")
    destination_port = optional(string, "")
    log              = optional(bool, false)
  }))
}

variable "dnsmasq_hosts" {
  description = "Dnsmasq static hosts"
  type = map(object({
    hostname  = string
    ip        = string
    mac       = string
    client_id = optional(string, "")
  }))
}

variable "unbound_forwards" {
  description = "Unbound query forwards. Setting verify_cn selects DNS over TLS."
  type = map(object({
    server_ip   = string
    server_port = optional(number, 853)
    domain      = optional(string, "")
    verify_cn   = optional(string, "")
  }))
}

variable "internal_wildcard" {
  description = "Domain whose names all resolve to one server"
  type = object({
    domain = string
    server = string
  })
}

variable "unbound_listen_interfaces" {
  description = "OPNsense interface identifiers Unbound answers queries on. Null leaves the setting unmanaged; an empty set means every interface."
  type        = set(string)
  default     = null
}

variable "unbound_outgoing_interfaces" {
  description = "OPNsense interface identifiers Unbound sends upstream queries from. Null leaves the setting unmanaged; an empty set means every interface."
  type        = set(string)
  default     = null
}

variable "interfaces" {
  description = "Interface assignments, including WAN and LAN"
  type = map(object({
    device           = string
    description      = optional(string)
    block_bogons     = optional(bool, false)
    block_private    = optional(bool, false)
    ipv4_type        = optional(string)
    ipv4_address     = optional(string)
    ipv6_type        = optional(string)
    track6_interface = optional(string)
    track6_prefix_id = optional(string)
  }))
}

variable "dnsmasq_interfaces" {
  description = "OPNsense interface identifiers Dnsmasq listens on"
  type        = set(string)
}

variable "dnsmasq_ranges" {
  description = "Dnsmasq DHCP ranges. IPv6 ranges set a constructor and use address suffixes."
  type = map(object({
    interface   = string
    start       = string
    end         = string
    constructor = optional(string, "")
    domain      = optional(string, "")
  }))
}
