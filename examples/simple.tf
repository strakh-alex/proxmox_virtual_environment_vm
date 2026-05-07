# Simple Example: Basic Proxmox VM with Cloud Image
# Minimal configuration to get started quickly

module "simple_vm" {
  source = "../"

  # Proxmox cluster setup
  proxmox_node = "pve"

  # VM identity
  vm_name = "ubuntu-simple"
  vm_id   = 100

  # Cloud image to deploy from
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

  # Basic cloud-init configuration
  cloud_init_variables = {
    hostname = "ubuntu-simple"
    username = "ubuntu"
    ssh_keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDr... your-ssh-public-key"
    ]
  }
}

# Access the deployed VM
output "vm_ip" {
  value = "Use DHCP to find the VM's IP address"
}

output "ssh_access" {
  value = "ssh ubuntu@<vm-ip>"
}
