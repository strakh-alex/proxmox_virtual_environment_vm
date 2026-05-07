# Proxmox Virtual Environment VM Module

A comprehensive Terraform module for provisioning virtual machines in Proxmox using cloud images. This module simplifies VM deployment from public cloud images (Ubuntu, Debian, etc.) with cloud-init integration.

## Features

- **Cloud Image Support**: Automatically downloads and provisions VMs from cloud images
- **Cloud-init Integration**: Customize VMs with user data scripts and SSH keys
- **Flexible Networking**: Support for static IPs, DHCP, and IPv6
- **Disk Management**: Configure boot disk and add additional storage
- **CPU/Memory Customization**: Fine-tune compute resources
- **Multiple Network Devices**: Support for multiple NICs
- **Validation**: Built-in input validation for safety

## Prerequisites

1. **Terraform** >= 1.0
2. **Proxmox VE** >= 7.0
3. **Proxmox Terraform Provider** (bpg/proxmox >= 0.40.0)
4. API credentials for Proxmox with sufficient permissions
5. Existing network bridges in Proxmox (e.g., vmbr0)

## Installation

### 1. Configure Proxmox Provider

Create a provider configuration file (e.g., `providers.tf`):

```hcl
provider "proxmox" {
  endpoint = "https://proxmox.example.com:8006"
  api_token = var.proxmox_api_token  # user@pam!tokenid=tokenvalue
  insecure = false  # Set to true for self-signed certificates
}
```

### 2. Module Usage

```hcl
module "proxmox_vm" {
  source = "./proxmox_virtual_environment_vm"

  # Required variables
  proxmox_node   = "proxmox-01"
  vm_name        = "ubuntu-vm-01"
  vm_id          = 100
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

  # Optional customizations
  cpu_cores   = 4
  memory_mb   = 4096
  disk_size_gb = 50
  
  cloud_init_variables = {
    hostname = "ubuntu-vm-01"
    username = "ubuntu"
    ssh_keys = [var.ssh_public_key]
    packages = ["curl", "git", "vim"]
  }
}
```

## Configuration Guide

### Proxmox Settings

| Variable | Description | Default |
|----------|-------------|---------|
| `proxmox_node` | Target Proxmox node name | (required) |
| `storage_datastore` | Datastore ID for VM storage | `local` |
| `storage_location` | Local path for temporary image | `/tmp` |

### Cloud Image

| Variable | Description | Example |
|----------|-------------|---------|
| `cloud_image_url` | URL to cloud image | `https://cloud-images.ubuntu.com/...` |
| `image_format` | Image format (qcow2/raw) | `qcow2` |

**Supported Cloud Images:**
- **Ubuntu**: https://cloud-images.ubuntu.com/releases/
- **Debian**: https://cloud.debian.org/images/
- **CentOS**: https://cloud.centos.org/centos/

### VM Identity

| Variable | Description | Constraints |
|----------|-------------|------------|
| `vm_name` | VM hostname | Alphanumeric, hyphens, dots only |
| `vm_id` | Unique VM ID | 100 - 999999999 |

### CPU Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `cpu_cores` | Number of CPU cores | `2` |
| `cpu_sockets` | Number of CPU sockets | `1` |
| `cpu_type` | CPU emulation type | `x86-64-v2-AES` |

### Memory Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `memory_mb` | Dedicated memory in MB | `2048` |
| `memory_floating` | Floating memory (balloon) in MB | `0` |

### Storage Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `disk_size_gb` | Boot disk size in GB | `40` |
| `disk_ssd` | Use SSD for boot disk | `false` |
| `scsi_hardware` | SCSI controller type | `virtio-scsi-pci` |
| `additional_disks` | Extra disks to attach | `[]` |

### Network Configuration

| Variable | Description | Default |
|----------|-------------|---------|
| `network_devices` | Network interface configuration | vmbr0/virtio |
| `ipv4_address` | Static IPv4 address | `""` (DHCP) |
| `ipv4_netmask` | IPv4 netmask (CIDR) | `24` |
| `ipv4_gateway` | IPv4 gateway | `""` |
| `ipv6_address` | Static IPv6 address | `""` (auto) |
| `ipv6_netmask` | IPv6 netmask (CIDR) | `64` |
| `ipv6_gateway` | IPv6 gateway | `""` |

### Cloud-init Configuration

The module uses cloud-init for VM customization. Key variables:

```hcl
cloud_init_variables = {
  hostname  = "vm-name"           # VM hostname
  username  = "ubuntu"            # Default user
  ssh_keys  = ["ssh-rsa ..."]     # SSH public keys
  packages  = ["curl", "git"]     # Additional packages to install
  runcmd    = ["apt-get update"]  # Commands to run on boot
}
```

### Other Settings

| Variable | Description | Default |
|----------|-------------|---------|
| `vga_type` | Display type | `serial0` |
| `bios_type` | BIOS type (seabios/ovmf) | `seabios` |
| `start_after_creation` | Auto-start VM | `true` |
| `tags` | VM tags | `[]` |

## Usage Examples

### Basic Ubuntu VM

```hcl
module "ubuntu_basic" {
  source = "./proxmox_virtual_environment_vm"

  proxmox_node        = "pve-01"
  vm_name             = "ubuntu-basic"
  vm_id               = 100
  cloud_image_url     = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
  cpu_cores           = 2
  memory_mb           = 2048
  ipv4_address        = "192.168.1.100"
  ipv4_gateway        = "192.168.1.1"
}
```

### Development VM with Custom Packages

```hcl
module "dev_vm" {
  source = "./proxmox_virtual_environment_vm"

  proxmox_node    = "pve-01"
  vm_name         = "dev-ubuntu"
  vm_id           = 101
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
  
  cpu_cores  = 4
  memory_mb  = 8192
  disk_size_gb = 100
  disk_ssd   = true

  cloud_init_variables = {
    hostname = "dev-ubuntu"
    username = "ubuntu"
    ssh_keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC..."
    ]
    packages = [
      "build-essential",
      "git",
      "docker.io",
      "docker-compose",
      "vim",
      "curl",
      "wget"
    ]
    runcmd = [
      "usermod -aG docker ubuntu",
      "systemctl enable docker"
    ]
  }

  network_devices = [
    {
      bridge = "vmbr0"
      model  = "virtio"
    }
  ]

  ipv4_address = "192.168.1.101"
  ipv4_gateway = "192.168.1.1"
}
```

### Multiple Disk VM

```hcl
module "storage_vm" {
  source = "./proxmox_virtual_environment_vm"

  proxmox_node    = "pve-01"
  vm_name         = "storage-vm"
  vm_id           = 102
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

  disk_size_gb = 50

  additional_disks = [
    {
      datastore_id = "local"
      interface    = "scsi1"
      size_gb      = 100
      ssd          = true
    },
    {
      datastore_id = "local"
      interface    = "scsi2"
      size_gb      = 200
      ssd          = false
    }
  ]

  ipv4_address = "192.168.1.102"
  ipv4_gateway = "192.168.1.1"
}
```

## Deployment Steps

### 1. Prepare Configuration

```bash
# Copy example configuration
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
vim terraform.tfvars
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Review Plan

```bash
terraform plan
```

### 4. Apply Configuration

```bash
terraform apply
```

## Post-Deployment

### Access VM

```bash
# If using DHCP, find the IP
ssh ubuntu@<vm-ip>

# If using static IP
ssh ubuntu@192.168.1.100
```

### Customize After Deployment

```bash
# Install guest agent (recommended)
sudo apt-get install qemu-guest-agent
sudo systemctl restart qemu-guest-agent

# Update system
sudo apt-get update && sudo apt-get upgrade -y
```

## Outputs

The module provides several outputs:

```hcl
output "vm_id"                  # VM ID
output "vm_name"                # VM name
output "node_name"              # Proxmox node
output "ipv4_address"           # Primary IPv4 address
output "ipv6_address"           # Primary IPv6 address
output "ssh_connection_string"  # SSH command suggestion
output "vm_resource_id"         # Full resource identifier
```

Access outputs:

```bash
terraform output vm_id
terraform output ssh_connection_string
```

## Troubleshooting

### Image Download Fails

- Verify the cloud image URL is accessible
- Check network connectivity
- Ensure sufficient disk space in `/tmp`

### VM Doesn't Start

- Check Proxmox logs: `journalctl -xe`
- Verify node has sufficient resources
- Ensure cloud-init syntax is valid

### SSH Access Issues

- Verify SSH key is correct
- Check cloud-init logs: `cloud-init status`
- Test from Proxmox console first

### Network Configuration Issues

- Verify bridge name matches Proxmox config
- Check Proxmox firewall rules
- Verify IP pool doesn't conflict

## Advanced Usage

### Multiple Instances

```hcl
module "vm_cluster" {
  for_each = {
    vm1 = { vm_id = 100, ip = "192.168.1.100" }
    vm2 = { vm_id = 101, ip = "192.168.1.101" }
    vm3 = { vm_id = 102, ip = "192.168.1.102" }
  }

  source = "./proxmox_virtual_environment_vm"

  proxmox_node    = "pve-01"
  vm_name         = "ubuntu-${each.key}"
  vm_id           = each.value.vm_id
  cloud_image_url = var.cloud_image_url
  ipv4_address    = each.value.ip
}
```

### Custom Cloud-init

Extend `cloud-init/user-data.tpl` with additional configuration sections:

```yaml
# Package management
package_update: true
package_upgrade: true

# Write files
write_files:
  - path: /etc/custom.conf
    content: |
      [config]
      value = example

# Apt packages
apt:
  preserve_sources_list: true
```

## Contributing

Contributions are welcome! Please ensure:

1. All variables have descriptions
2. Input validation is included
3. Examples are provided
4. Documentation is updated

## License

MIT License - See LICENSE file for details

## Support

For issues or questions:
1. Check Proxmox logs
2. Review cloud-init logs in VM
3. Verify Terraform state
4. Check Proxmox provider documentation

## Related Resources

- [Bpg/Proxmox Provider](https://github.com/bpg/terraform-provider-proxmox)
- [Proxmox Documentation](https://pve.proxmox.com/wiki/)
- [Cloud-init Documentation](https://cloud-init.io/)
- [Ubuntu Cloud Images](https://cloud-images.ubuntu.com/)
