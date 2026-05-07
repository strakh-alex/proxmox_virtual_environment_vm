# Advanced Example: Complete Proxmox VM Module Usage
# This example demonstrates all available features of the module

# Import the module
module "proxmox_vm_advanced" {
  source = "./proxmox_virtual_environment_vm"

  # ==================== PROXMOX CONFIGURATION ====================
  proxmox_node      = "proxmox-01"
  storage_datastore = "local-lvm"
  storage_location  = "/var/lib/vz/images"

  # ==================== CLOUD IMAGE ====================
  # Using Ubuntu 22.04 LTS as example
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
  image_format    = "qcow2"

  # ==================== VM IDENTITY ====================
  vm_name = "ubuntu-server-prod"
  vm_id   = 100

  # ==================== CPU CONFIGURATION ====================
  cpu_cores   = 4          # 4 vCPU cores
  cpu_sockets = 1          # 1 socket (4 cores x 1 socket = 4 vCPU)
  cpu_type    = "x86-64-v2-AES"

  # ==================== MEMORY CONFIGURATION ====================
  memory_mb       = 8192   # 8 GB dedicated RAM
  memory_floating = 2048   # 2 GB floating (balloon) memory

  # ==================== STORAGE CONFIGURATION ====================
  disk_size_gb = 100       # 100 GB boot disk
  disk_ssd     = true      # Use SSD for better performance

  # Optional: Add additional storage disks
  additional_disks = [
    {
      datastore_id = "local-lvm"
      interface    = "scsi1"
      size_gb      = 200
      ssd          = true
    },
    {
      datastore_id = "local-lvm"
      interface    = "scsi2"
      size_gb      = 500
      ssd          = false  # HDD for archive storage
    }
  ]

  # ==================== NETWORK CONFIGURATION ====================
  network_devices = [
    {
      bridge = "vmbr0"
      model  = "virtio"
    }
    # Optional: Add secondary NIC for management network
    # {
    #   bridge = "vmbr1"
    #   model  = "virtio"
    # }
  ]

  # Use static IP instead of DHCP
  ipv4_address = "192.168.1.100"
  ipv4_netmask = 24
  ipv4_gateway = "192.168.1.1"

  # IPv6 configuration (optional)
  ipv6_address = ""  # Empty = auto-configuration
  ipv6_netmask = 64
  ipv6_gateway = ""

  # ==================== DISPLAY CONFIGURATION ====================
  vga_type  = "serial0"    # Serial console (recommended for servers)
  bios_type = "seabios"    # SeaBIOS (or "ovmf" for UEFI)

  # ==================== CLOUD-INIT CONFIGURATION ====================
  cloud_init_variables = {
    # VM hostname
    hostname = "ubuntu-server-prod"

    # Default SSH user created by cloud-init
    username = "ubuntu"

    # SSH public keys for passwordless authentication
    ssh_keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDr... your-ssh-key-1",
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCt... your-ssh-key-2"
    ]

    # Additional packages to install on first boot
    packages = [
      # System utilities
      "curl",
      "wget",
      "git",
      "vim",
      "htop",
      "net-tools",
      "dnsutils",
      "traceroute",
      "telnet",

      # Monitoring
      "sysstat",
      "iotop",

      # Container/VM tools
      "qemu-guest-agent",
      "cloud-utils",

      # Development
      "build-essential",
      "python3-pip",

      # Optional: Docker
      "docker.io",
      "docker-compose"
    ]

    # Commands to run on first boot (after packages installed)
    runcmd = [
      # Update system
      "apt-get update",
      "apt-get full-upgrade -y",

      # Enable and start qemu-guest-agent
      "systemctl enable qemu-guest-agent",
      "systemctl restart qemu-guest-agent",

      # Optional: Setup Docker
      "usermod -aG docker ubuntu",
      "systemctl enable docker",

      # Optional: Custom configuration
      "echo 'VM provisioned at $(date)' >> /var/log/provision.log",

      # Optional: Disable root login
      "sed -i 's/#PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config",
      "systemctl restart ssh"
    ]
  }

  # Include network configuration via cloud-init
  include_network_config = false

  # ==================== VM LIFECYCLE ====================
  start_after_creation = true

  # Tags for organization and filtering
  tags = [
    "production",
    "ubuntu-22.04",
    "terraform-managed",
    "application-server"
  ]
}

# ==================== EXAMPLE OUTPUTS ====================
output "vm_info" {
  description = "Virtual machine information"
  value = {
    vm_id  = module.proxmox_vm_advanced.vm_id
    vm_name = module.proxmox_vm_advanced.vm_name
    node   = module.proxmox_vm_advanced.node_name
    ip     = module.proxmox_vm_advanced.ipv4_address
  }
}

output "ssh_command" {
  description = "SSH command to connect to the VM"
  value       = module.proxmox_vm_advanced.ssh_connection_string
}

# ==================== EXAMPLE: MULTIPLE VMs ====================
# Uncomment to create multiple VMs from the same configuration

# locals {
#   vms = {
#     web-01 = {
#       vm_id     = 101
#       ipv4_addr = "192.168.1.101"
#       hostname  = "web-01"
#     }
#     web-02 = {
#       vm_id     = 102
#       ipv4_addr = "192.168.1.102"
#       hostname  = "web-02"
#     }
#     db-01 = {
#       vm_id     = 110
#       ipv4_addr = "192.168.1.110"
#       hostname  = "db-01"
#     }
#   }
# }
#
# module "proxmox_vms" {
#   for_each = local.vms
#
#   source = "./proxmox_virtual_environment_vm"
#
#   proxmox_node    = "proxmox-01"
#   cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
#
#   vm_name       = each.value.hostname
#   vm_id         = each.value.vm_id
#   ipv4_address  = each.value.ipv4_addr
#   ipv4_gateway  = "192.168.1.1"
#
#   cpu_cores = 2
#   memory_mb = 4096
#
#   cloud_init_variables = {
#     hostname = each.value.hostname
#     username = "ubuntu"
#     ssh_keys = ["ssh-rsa AAAAB3NzaC1yc2E..."]
#   }
# }
