variable "node_name" {
  description = "Proxmox node the VMs run on"
  type        = string
}

variable "talos_dir" {
  description = "Directory holding talenv.yaml and nodes/<name>.yaml"
  type        = string
}

variable "nodes" {
  description = "Talos node VMs, keyed by hostname"
  type = map(object({
    vm_id     = number
    cores     = number # per socket
    memory_mb = number

    # Install media, only booted while the system disk is blank.
    # Defaults to the managed image for the node's schematic.
    iso_file_id = optional(string)

    sockets        = optional(number, 2)
    datastore_id   = optional(string, "local-lvm")
    system_disk_gb = optional(number, 200)

    # Physical disks attached as scsi1, scsi2, ...
    passthrough_disks = optional(list(object({
      path    = string
      size_gb = number
    })), [])

    # Host PCI addresses and USB vendor:product IDs (changes need root@pam)
    pci_devices = optional(list(string), [])
    usb_devices = optional(list(string), [])
  }))
}

variable "bridge" {
  description = "Proxmox bridge the VMs attach to"
  type        = string
}

variable "vlan_id" {
  description = "VLAN tag of the VMs' network interface"
  type        = number
}
