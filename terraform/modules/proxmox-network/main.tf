# Proxmox host bridges. Applying a change here reloads the host's networking, so
# have console access ready: a mistake can cut off the API and SSH.

resource "proxmox_network_linux_bridge" "this" {
  for_each = var.bridges

  node_name  = var.node_name
  name       = each.key
  address    = each.value.address
  gateway    = each.value.gateway
  ports      = each.value.ports
  vlan_aware = each.value.vlan_aware
  vids       = each.value.vids

  lifecycle {
    prevent_destroy = true
  }
}
