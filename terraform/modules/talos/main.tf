# Talos node VMs and their install media. Talos itself is configured and upgraded
# with talosctl, see ../../../talos.

locals {
  talos_version = yamldecode(file("${var.talos_dir}/talenv.yaml"))["talosVersion"]

  node_configs = { for name, _ in var.nodes : name => file("${var.talos_dir}/nodes/${name}.yaml") }

  # Taken from the LinkAliasConfig selector, so the VM and Talos always agree
  mac_addresses = {
    for name, config in local.node_configs : name => upper(regex("glob\\(\"([0-9a-fA-F:]{17})\"", config)[0])
  }

  # Image factory schematic of each node, read from its installer image
  schematics = {
    for name, config in local.node_configs : name => regex(
      "factory\\.talos\\.dev/installer/([0-9a-f]{64})",
      config
    )[0]
  }
}

# One ISO per distinct schematic. The file name carries no version, so a Talos
# bump replaces the file in place and VMs that use it need no change.
resource "proxmox_download_file" "talos_iso" {
  for_each = toset(values(local.schematics))

  node_name    = var.node_name
  datastore_id = "local"
  content_type = "iso"
  file_name    = "talos-${substr(each.key, 0, 12)}-nocloud-amd64.iso"
  url          = "https://factory.talos.dev/image/${each.key}/${local.talos_version}/nocloud-amd64.iso"
  overwrite    = false
}

resource "proxmox_virtual_environment_vm" "node" {
  for_each = var.nodes

  name      = each.key
  node_name = var.node_name
  vm_id     = each.value.vm_id

  started             = true
  on_boot             = true
  reboot_after_update = false # reboot nodes by hand, one at a time

  boot_order    = ["scsi0", "ide2", "net0"]
  scsi_hardware = "virtio-scsi-single"

  agent {
    enabled = true
  }

  cpu {
    cores   = each.value.cores
    sockets = each.value.sockets
    type    = "host"
    numa    = true
  }

  memory {
    dedicated = each.value.memory_mb
    floating  = 0
  }

  operating_system {
    type = "l26"
  }

  cdrom {
    interface = "ide2"
    file_id   = coalesce(each.value.iso_file_id, proxmox_download_file.talos_iso[local.schematics[each.key]].id)
  }

  disk {
    interface    = "scsi0"
    datastore_id = each.value.datastore_id
    file_format  = "raw"
    size         = each.value.system_disk_gb
    iothread     = true
    ssd          = true
  }

  dynamic "disk" {
    for_each = each.value.passthrough_disks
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
    mac_address = local.mac_addresses[each.key]
    model       = "virtio"
    firewall    = true
  }

  dynamic "hostpci" {
    for_each = each.value.pci_devices
    content {
      device = "hostpci${hostpci.key}"
      id     = hostpci.value
      rombar = true
    }
  }

  dynamic "usb" {
    for_each = each.value.usb_devices
    content {
      host = usb.value
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
