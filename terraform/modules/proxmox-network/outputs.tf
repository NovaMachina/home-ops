output "bridge_names" {
  description = "Bridge names, available once each bridge exists"
  value       = { for k, b in proxmox_network_linux_bridge.this : k => b.name }
}
