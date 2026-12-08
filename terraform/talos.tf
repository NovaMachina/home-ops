locals {
  # Install media of the adopted VMs, uploaded by hand and not managed here.
  # Drop a node's iso_file_id to move it to the managed image.
  iso_qemu            = "local:iso/nocloud-qemu-amd64.iso"
  iso_i915_mei        = "local:iso/nocloud-i915-mei-qemu-amd64.iso"
  iso_i915_gasket_mei = "local:iso/nocloud-i915-gasket-mei-qemu-amd64.iso"

  talos_nodes = {
    talos-controller-01 = { vm_id = 100, cores = 2, memory_mb = 8192, iso_file_id = local.iso_qemu }
    talos-controller-02 = { vm_id = 101, cores = 2, memory_mb = 8192, iso_file_id = local.iso_qemu }
    talos-controller-03 = { vm_id = 102, cores = 2, memory_mb = 8192, iso_file_id = local.iso_qemu }
    talos-worker-01 = {
      vm_id       = 103, cores = 4, memory_mb = 16384, iso_file_id = local.iso_qemu
      usb_devices = ["10c4:ea60"]
    }
    talos-worker-02 = {
      vm_id       = 104, cores = 4, memory_mb = 16384, iso_file_id = local.iso_i915_gasket_mei
      pci_devices = ["0000:81:00", "0000:84:00.0"]
    }
    talos-worker-03 = { vm_id = 105, cores = 4, memory_mb = 16384, iso_file_id = local.iso_i915_mei }
    talos-storage-01 = {
      vm_id             = 106, cores = 3, memory_mb = 16384, iso_file_id = local.iso_qemu
      passthrough_disks = [{ path = "/dev/disk/by-id/ata-Samsung_SSD_870_EVO_500GB_S6PXNU0X305900P", size_gb = 465 }]
    }
    talos-storage-02 = {
      vm_id             = 107, cores = 3, memory_mb = 16384, iso_file_id = local.iso_qemu
      passthrough_disks = [{ path = "/dev/disk/by-id/ata-Samsung_SSD_870_EVO_500GB_S6PXNL0Y400134N", size_gb = 465 }]
    }
    talos-storage-03 = {
      vm_id             = 108, cores = 3, memory_mb = 16384, iso_file_id = local.iso_qemu
      passthrough_disks = [{ path = "/dev/disk/by-id/ata-Samsung_SSD_870_EVO_500GB_S6PXNL0Y400440D", size_gb = 465 }]
    }
  }
}

module "talos" {
  source = "./modules/talos"

  node_name = var.proxmox_node_name
  talos_dir = "${path.root}/../talos"
  nodes     = local.talos_nodes
  bridge    = module.proxmox_network.bridge_names["vmbr1"]
  vlan_id   = local.vlans.virtual_machines.tag
}
