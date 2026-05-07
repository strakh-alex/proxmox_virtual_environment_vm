# Outputs for Proxmox VM Module

output "vm_id" {
  description = "The VM ID"
  value       = proxmox_virtual_environment_vm.cloud_vm.vm_id
}

output "vm_name" {
  description = "The VM name"
  value       = proxmox_virtual_environment_vm.cloud_vm.name
}

output "node_name" {
  description = "The Proxmox node where the VM is running"
  value       = proxmox_virtual_environment_vm.cloud_vm.node_name
}

output "ipv4_address" {
  description = "The primary IPv4 address of the VM"
  value       = var.ipv4_address != "" ? var.ipv4_address : "DHCP - check Proxmox console"
}

output "ipv6_address" {
  description = "The primary IPv6 address of the VM"
  value       = var.ipv6_address != "" ? var.ipv6_address : "Auto - check Proxmox console"
}

output "vm_status" {
  description = "Current status of the VM"
  value       = "Check Proxmox interface for VM ${proxmox_virtual_environment_vm.cloud_vm.name}"
}

output "ssh_connection_string" {
  description = "SSH connection string (if IP is set)"
  value       = var.ipv4_address != "" ? "ssh -i /path/to/key ${var.cloud_init_variables.username}@${var.ipv4_address}" : "IP address not set - use DHCP assigned address"
}

output "cloud_init_config_id" {
  description = "ID of the cloud-init user data file"
  value       = proxmox_virtual_environment_file.cloud_init_user_data.id
}

output "vm_resource_id" {
  description = "Full resource identifier for the VM"
  value       = proxmox_virtual_environment_vm.cloud_vm.id
}
