locals {
  proxmox_node = "proxmox"

  talos_version = yamldecode(file("${path.module}/../talos/talenv.yaml"))["talosVersion"]

  # Install media of the adopted VMs, uploaded by hand and not managed here.
  # Drop a node's iso_file_id to move it to the managed image.
  iso_qemu            = "local:iso/nocloud-qemu-amd64.iso"
  iso_i915_mei        = "local:iso/nocloud-i915-mei-qemu-amd64.iso"
  iso_i915_gasket_mei = "local:iso/nocloud-i915-gasket-mei-qemu-amd64.iso"

  talos_nodes = {
    talos-controller-01 = { vm_id = 100, cores = 2, memory_mb = 8192, mac_address = "BC:24:11:62:16:2F", iso_file_id = local.iso_qemu }
    talos-controller-02 = { vm_id = 101, cores = 2, memory_mb = 8192, mac_address = "BC:24:11:45:12:3A", iso_file_id = local.iso_qemu }
    talos-controller-03 = { vm_id = 102, cores = 2, memory_mb = 8192, mac_address = "BC:24:11:03:13:11", iso_file_id = local.iso_qemu }
    talos-worker-01 = {
      vm_id       = 103, cores = 4, memory_mb = 16384, mac_address = "BC:24:11:1A:AA:95", iso_file_id = local.iso_qemu
      usb_devices = ["10c4:ea60"]
    }
    talos-worker-02 = {
      vm_id       = 104, cores = 4, memory_mb = 16384, mac_address = "BC:24:11:DB:1B:82", iso_file_id = local.iso_i915_gasket_mei
      pci_devices = ["0000:81:00", "0000:84:00.0"]
    }
    talos-worker-03 = { vm_id = 105, cores = 4, memory_mb = 16384, mac_address = "BC:24:11:DB:E5:53", iso_file_id = local.iso_i915_mei }
    talos-storage-01 = {
      vm_id             = 106, cores = 3, memory_mb = 16384, mac_address = "BC:24:11:22:12:F2", iso_file_id = local.iso_qemu
      passthrough_disks = [{ path = "/dev/disk/by-id/ata-Samsung_SSD_870_EVO_500GB_S6PXNU0X305900P", size_gb = 465 }]
    }
    talos-storage-02 = {
      vm_id             = 107, cores = 3, memory_mb = 16384, mac_address = "BC:24:11:20:CE:04", iso_file_id = local.iso_qemu
      passthrough_disks = [{ path = "/dev/disk/by-id/ata-Samsung_SSD_870_EVO_500GB_S6PXNL0Y400134N", size_gb = 465 }]
    }
    talos-storage-03 = {
      vm_id             = 108, cores = 3, memory_mb = 16384, mac_address = "BC:24:11:0F:C0:37", iso_file_id = local.iso_qemu
      passthrough_disks = [{ path = "/dev/disk/by-id/ata-Samsung_SSD_870_EVO_500GB_S6PXNL0Y400440D", size_gb = 465 }]
    }
  }

  # Image factory schematic of each node, read from its installer image
  talos_schematics = {
    for name, _ in local.talos_nodes : name => regex(
      "factory\\.talos\\.dev/installer/([0-9a-f]{64})",
      file("${path.module}/../talos/nodes/${name}.yaml")
    )[0]
  }
}

# One ISO per distinct schematic. The file name carries no version, so a Talos
# bump replaces the file in place and VMs that use it need no change.
resource "proxmox_download_file" "talos_iso" {
  for_each = toset(values(local.talos_schematics))

  node_name    = local.proxmox_node
  datastore_id = "local"
  content_type = "iso"
  file_name    = "talos-${substr(each.key, 0, 12)}-nocloud-amd64.iso"
  url          = "https://factory.talos.dev/image/${each.key}/${local.talos_version}/nocloud-amd64.iso"
  overwrite    = false
}

module "talos_vm" {
  source   = "./modules/proxmox-talos-vm"
  for_each = local.talos_nodes

  name        = each.key
  node_name   = local.proxmox_node
  vm_id       = each.value.vm_id
  cores       = each.value.cores
  memory_mb   = each.value.memory_mb
  mac_address = each.value.mac_address

  iso_file_id = lookup(each.value, "iso_file_id", proxmox_download_file.talos_iso[local.talos_schematics[each.key]].id)

  passthrough_disks = lookup(each.value, "passthrough_disks", [])
  pci_devices       = lookup(each.value, "pci_devices", [])
  usb_devices       = lookup(each.value, "usb_devices", [])
}

# Adopt the existing VMs. Safe to delete once applied.
import {
  for_each = local.talos_nodes
  to       = module.talos_vm[each.key].proxmox_virtual_environment_vm.this
  id       = "${local.proxmox_node}/${each.value.vm_id}"
}
