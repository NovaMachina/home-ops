variable "opnsense_uri" {
  description = "Base URL of the OPNsense API, e.g. https://192.0.2.1"
  type        = string
  default     = "https://opnsense.example.com"
}

variable "opnsense_insecure" {
  description = "Skip TLS verification for the OPNsense API (self-signed cert)"
  type        = bool
  default     = true
}

variable "proxmox_endpoint" {
  description = "Base URL of the Proxmox VE API, e.g. https://192.0.2.2:8006"
  type        = string
  default     = "https://proxmox.example.com:8006"
}

variable "proxmox_node_name" {
  description = "Name of the Proxmox VE node"
  type        = string
  default     = "pve"
}

variable "proxmox_insecure" {
  description = "Skip TLS verification for the Proxmox API (self-signed cert)"
  type        = bool
  default     = true
}

variable "proxmox_ssh_username" {
  description = "SSH user on the Proxmox node for operations that require it"
  type        = string
  default     = "root"
}
