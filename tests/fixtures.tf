# Test Fixtures for Module - Simple configurations
# Used by Terraform testing framework

terraform {
  required_version = ">= 1.6"
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.40.0"
    }
  }
}

# Note: Provider configuration intentionally omitted for testing
# Tests run in 'plan' mode without actual provider connection

# Fixture: Minimal configuration
module "fixture_minimal" {
  source = "../"

  proxmox_node    = "fixture-node"
  vm_name         = "fixture-minimal"
  vm_id           = 900
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
}

# Fixture: Full configuration
module "fixture_full" {
  source = "../"

  proxmox_node    = "fixture-node"
  vm_name         = "fixture-full"
  vm_id           = 901
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

  cpu_cores    = 4
  memory_mb    = 8192
  disk_size_gb = 100
  disk_ssd     = true

  ipv4_address = "10.0.0.100"
  ipv4_gateway = "10.0.0.1"

  cloud_init_variables = {
    hostname = "fixture-full"
    username = "ubuntu"
    packages = ["curl", "git"]
  }
}
