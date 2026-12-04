# A Talos node. Talos itself is configured and upgraded with talosctl, see ../../../talos.
resource "proxmox_virtual_environment_vm" "this" {
  name      = var.name
  node_name = var.node_name
  vm_id     = var.vm_id

  started             = true
  on_boot             = true
  reboot_after_update = false # reboot nodes by hand, one at a time

  boot_order    = ["scsi0", "ide2", "net0"]
  scsi_hardware = "virtio-scsi-single"

  agent {
    enabled = true
  }

  cpu {
    cores   = var.cores
    sockets = var.sockets
    type    = "host"
    numa    = true
  }

  memory {
    dedicated = var.memory_mb
    floating  = 0
  }

  operating_system {
    type = "l26"
  }

  cdrom {
    interface = "ide2"
    file_id   = var.iso_file_id
  }

  disk {
    interface    = "scsi0"
    datastore_id = var.datastore_id
    file_format  = "raw"
    size         = var.system_disk_gb
    iothread     = true
    ssd          = true
  }

  dynamic "disk" {
    for_each = var.passthrough_disks
    content {
      interface         = "scsi${disk.key + 1}"
      datastore_id      = ""
      path_in_datastore = disk.value.path
      size              = disk.value.size_gb
      ssd               = true
    }
  }

  network_device {
    bridge      = var.bridge
    vlan_id     = var.vlan_id
    mac_address = var.mac_address
    model       = "virtio"
    firewall    = true
  }

  dynamic "hostpci" {
    for_each = var.pci_devices
    content {
      device = "hostpci${hostpci.key}"
      id     = hostpci.value
      rombar = true
    }
  }

  dynamic "usb" {
    for_each = var.usb_devices
    content {
      host = usb.value
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
