# Proxmox host bridges
module "proxmox_network" {
  source = "./modules/proxmox-network"

  node_name = var.proxmox_node_name

  bridges = {
    # Management: holds the host's address and default route
    vmbr0 = { address = "10.0.10.2/24", gateway = "10.0.10.1", ports = ["eno1"] }
    # VLAN trunk for guests
    vmbr1 = { ports = ["enp3s0f1"], vlan_aware = true, vids = "2-4094" }
  }
}
