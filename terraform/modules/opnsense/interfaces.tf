# VLAN interfaces on the OPNsense firewall.

data "opnsense_interface" "lan" {
  device = var.lan_device
}

resource "opnsense_interfaces_vlan" "this" {
  for_each = var.vlans

  description = each.value.description
  device      = each.value.device
  parent      = data.opnsense_interface.lan.device
  priority    = 0
  tag         = each.value.tag
}
