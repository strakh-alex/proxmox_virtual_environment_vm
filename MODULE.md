# Terraform Module: Proxmox Virtual Environment VM

[![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.0-blue.svg)](https://www.terraform.io)
[![Proxmox Provider](https://img.shields.io/badge/provider-bpg%2Fproxmox%20%3E%3D0.40.0-blue.svg)](https://github.com/bpg/terraform-provider-proxmox)

Terraform module for provisioning virtual machines on Proxmox VE from cloud images with complete cloud-init support.

## Features

- 🚀 **Cloud Image Support** - Deploy from Ubuntu, Debian, CentOS, and other cloud images
- ☁️ **Cloud-init Integration** - Full customization with user data scripts
- 🔐 **SSH Key Management** - Automated SSH key deployment
- 🌐 **Flexible Networking** - Static IPs, DHCP, IPv4 and IPv6 support
- 💾 **Storage Options** - Multiple disks, SSD support, configurable sizes
- ⚙️ **Resource Control** - Fine-grained CPU, memory, and BIOS configuration
- ✅ **Input Validation** - Built-in validation for all variables
- 📋 **Complete Documentation** - Extensive examples and guides

## Requirements

| Requirement | Version |
|-------------|---------|
| Terraform | >= 1.0 |
| Proxmox VE | >= 7.0 |
| bpg/proxmox provider | >= 0.40.0 |

## Providers

| Name | Version |
|------|---------|
| proxmox | >= 0.40.0 |
| http | >= 3.0 |
| local | >= 2.0 |

## Usage

### Basic Example

```hcl
terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.40"
    }
  }
}

provider "proxmox" {
  endpoint = "https://proxmox.example.com:8006"
  api_token = "terraform@pam!token=uuid"
  insecure = false
}

module "ubuntu_vm" {
  source = "./proxmox_virtual_environment_vm"

  proxmox_node    = "pve-01"
  vm_name         = "ubuntu-server"
  vm_id           = 100
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

  cpu_cores   = 4
  memory_mb   = 8192
  disk_size_gb = 100

  ipv4_address = "192.168.1.100"
  ipv4_gateway = "192.168.1.1"

  cloud_init_variables = {
    hostname = "ubuntu-server"
    username = "ubuntu"
    ssh_keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAA..."
    ]
    packages = [
      "curl",
      "git",
      "docker.io"
    ]
  }
}
```

### Multiple VMs with for_each

```hcl
module "vms" {
  for_each = {
    web-01 = { vm_id = 100, ip = "192.168.1.100" }
    web-02 = { vm_id = 101, ip = "192.168.1.101" }
    db-01  = { vm_id = 110, ip = "192.168.1.110" }
  }

  source         = "./proxmox_virtual_environment_vm"
  proxmox_node   = "pve-01"
  vm_name        = each.key
  vm_id          = each.value.vm_id
  ipv4_address   = each.value.ip
  ipv4_gateway   = "192.168.1.1"
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

  cpu_cores = 2
  memory_mb = 4096

  cloud_init_variables = {
    hostname = each.key
  }
}
```

## Inputs

### Proxmox Configuration

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| proxmox_node | Proxmox node name | string | - | yes |
| storage_datastore | Datastore ID for VM storage | string | `local` | no |
| storage_location | Local path for cloud image download | string | `/tmp` | no |

### Cloud Image

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| cloud_image_url | URL to cloud image | string | - | yes |
| image_format | Image format (qcow2 or raw) | string | `qcow2` | no |

### VM Identity

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| vm_name | VM hostname | string | - | yes |
| vm_id | Unique VM ID (100-999999999) | number | - | yes |

### CPU Configuration

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| cpu_cores | Number of CPU cores | number | `2` | no |
| cpu_sockets | Number of CPU sockets | number | `1` | no |
| cpu_type | CPU emulation type | string | `x86-64-v2-AES` | no |

### Memory Configuration

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| memory_mb | Dedicated memory in MB | number | `2048` | no |
| memory_floating | Floating memory (balloon) in MB | number | `0` | no |

### Disk Configuration

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| disk_size_gb | Boot disk size in GB | number | `40` | no |
| disk_ssd | Use SSD for boot disk | bool | `false` | no |
| scsi_hardware | SCSI hardware type | string | `virtio-scsi-pci` | no |
| additional_disks | Additional disks to attach | list(object({...})) | `[]` | no |

### Network Configuration

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| network_devices | Network device configuration | list(object({...})) | vmbr0/virtio | no |
| ipv4_address | Static IPv4 address | string | `""` (DHCP) | no |
| ipv4_netmask | IPv4 netmask (CIDR) | number | `24` | no |
| ipv4_gateway | IPv4 gateway address | string | `""` | no |
| ipv6_address | Static IPv6 address | string | `""` (auto) | no |
| ipv6_netmask | IPv6 netmask (CIDR) | number | `64` | no |
| ipv6_gateway | IPv6 gateway address | string | `""` | no |

### Display & BIOS

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| vga_type | VGA display type | string | `serial0` | no |
| bios_type | BIOS type (seabios or ovmf) | string | `seabios` | no |

### Cloud-init

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| cloud_init_variables | Cloud-init template variables | map(any) | {...} | no |
| include_network_config | Include network config with cloud-init | bool | `false` | no |

### VM Lifecycle

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| start_after_creation | Auto-start VM after creation | bool | `true` | no |
| tags | VM tags | list(string) | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| vm_id | The VM ID |
| vm_name | The VM name |
| node_name | Proxmox node name |
| ipv4_address | Primary IPv4 address |
| ipv6_address | Primary IPv6 address |
| ssh_connection_string | SSH connection command |
| cloud_init_config_id | Cloud-init user data file ID |
| vm_resource_id | Full resource identifier |

## Cloud Images

### Ubuntu

Latest LTS versions:
- **Jammy (22.04 LTS)**: https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img
- **Focal (20.04 LTS)**: https://cloud-images.ubuntu.com/releases/focal/release/ubuntu-20.04-server-cloudimg-amd64.img
- **Bionic (18.04 LTS)**: https://cloud-images.ubuntu.com/releases/bionic/release/ubuntu-18.04-server-cloudimg-amd64.img

### Debian

- **Bookworm (12)**: https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-genericcloud-amd64.qcow2
- **Bullseye (11)**: https://cloud.debian.org/images/cloud/bullseye/latest/debian-11-genericcloud-amd64.qcow2

### Other

- **CentOS**: https://cloud.centos.org/
- **Rocky Linux**: https://rockylinux.org/download/
- **AlmaLinux**: https://mirrors.almalinux.org/

## Cloud-init Variables

The `cloud_init_variables` map supports:

```hcl
cloud_init_variables = {
  hostname  = "vm-hostname"           # VM hostname
  username  = "ubuntu"                # Default SSH user
  ssh_keys  = ["ssh-rsa ..."]         # SSH public keys
  packages  = ["curl", "git"]         # Packages to install
  runcmd    = ["apt-get update"]      # Commands to run on boot
}
```

## Directory Structure

```
proxmox_virtual_environment_vm/
├── main.tf                          # Main module resources
├── variables.tf                     # Input variables
├── outputs.tf                       # Output values
├── versions.tf                      # Terraform/provider versions
├── cloud-init/
│   ├── user-data.tpl               # Cloud-init template
│   └── network-config.yaml          # Network configuration
├── examples/
│   ├── simple.tf                    # Basic example
│   ├── advanced.tf                  # Advanced example
│   ├── kubernetes-cluster.tf        # K8s example
│   └── README.md                    # Example documentation
├── terraform.tfvars.example         # Example variables
├── providers.tf.example             # Provider configuration
├── README.md                        # Full documentation
├── QUICKSTART.md                    # Quick start guide
└── .gitignore                       # Git ignore rules
```

## Common Tasks

### Deploy Single Server

```bash
terraform apply -var-file=terraform.tfvars
```

### Deploy Multiple Instances

Use `for_each` in your configuration:

```hcl
module "app_servers" {
  for_each = var.servers
  source   = "./proxmox_virtual_environment_vm"
  
  vm_name = each.key
  vm_id   = each.value.vm_id
  # ... other config
}
```

### Install Custom Packages

Extend the `packages` list:

```hcl
packages = [
  "curl",
  "git",
  "docker.io",
  "nodejs",
  "npm"
]
```

### Configure Post-Boot Commands

Use `runcmd`:

```hcl
runcmd = [
  "apt-get update",
  "apt-get install -y custom-app",
  "systemctl enable custom-app"
]
```

### Add Storage Disks

Configure `additional_disks`:

```hcl
additional_disks = [
  {
    datastore_id = "local-lvm"
    interface    = "scsi1"
    size_gb      = 200
    ssd          = true
  }
]
```

## Troubleshooting

### Cloud Image Download Fails

```bash
# Test URL accessibility
curl -I https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img
```

### VM Won't Start

```bash
# Check Proxmox logs
ssh root@proxmox journalctl -xe

# Check cloud-init status
ssh ubuntu@vm-ip cloud-init status
```

### SSH Connection Issues

```bash
# Verify SSH key
cat ~/.ssh/id_rsa.pub

# Test SSH verbosely
ssh -vvv ubuntu@vm-ip
```

## Support

For issues and questions:
1. Check [README.md](README.md) for detailed documentation
2. Review [examples/](examples/) directory
3. Check Proxmox logs: `journalctl -xe`
4. Check cloud-init logs in VM: `cloud-init logs`

## License

MIT License - See LICENSE file for details

## Contributing

Contributions welcome! Please ensure:
- All variables have descriptions
- Input validation is included
- Examples are provided
- Documentation is updated

## References

- [Proxmox VE Documentation](https://pve.proxmox.com/wiki/)
- [bpg/proxmox Provider](https://github.com/bpg/terraform-provider-proxmox)
- [Terraform Documentation](https://www.terraform.io/docs)
- [Cloud-init Documentation](https://cloud-init.io/)
- [Terraform Module Documentation](https://www.terraform.io/language/modules)
