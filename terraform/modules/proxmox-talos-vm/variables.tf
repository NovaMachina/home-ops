variable "name" {
  type = string
}

variable "node_name" {
  type = string
}

variable "vm_id" {
  type = number
}

variable "cores" {
  description = "Cores per socket"
  type        = number
}

variable "sockets" {
  type    = number
  default = 2
}

variable "memory_mb" {
  type = number
}

variable "mac_address" {
  description = "Must match the LinkAliasConfig selector in talos/nodes/<name>.yaml"
  type        = string
}

variable "iso_file_id" {
  description = "Install media; only booted while the system disk is blank"
  type        = string
}

variable "datastore_id" {
  type    = string
  default = "local-lvm"
}

variable "system_disk_gb" {
  type    = number
  default = 200
}

variable "bridge" {
  type    = string
  default = "vmbr1"
}

variable "vlan_id" {
  type    = number
  default = 400
}

variable "passthrough_disks" {
  description = "Physical disks attached as scsi1, scsi2, ..."
  type = list(object({
    path    = string
    size_gb = number
  }))
  default = []
}

variable "pci_devices" {
  description = "Host PCI addresses, attached as hostpci0, hostpci1, ... (changes need root@pam)"
  type        = list(string)
  default     = []
}

variable "usb_devices" {
  description = "Host USB vendor:product IDs (changes need root@pam)"
  type        = list(string)
  default     = []
}
