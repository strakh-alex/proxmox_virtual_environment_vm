# Proxmox VM Module - Quick Start Guide

## What's Included

This Terraform module provides everything needed to provision virtual machines on Proxmox VE using cloud images with full cloud-init support.

### Core Module Files

| File | Purpose |
|------|---------|
| `main.tf` | Main module resources - Proxmox VM creation, cloud-init setup |
| `variables.tf` | Input variable definitions with validation and defaults |
| `outputs.tf` | Output values - VM info, connection strings |
| `versions.tf` | Terraform and provider version constraints |

### Configuration Templates

| File | Purpose |
|------|---------|
| `terraform.tfvars.example` | Example variable values (copy to `terraform.tfvars`) |
| `providers.tf.example` | Proxmox provider configuration example |

### Cloud-init Templates

| File | Purpose |
|------|---------|
| `cloud-init/user-data.tpl` | Cloud-init user data template |
| `cloud-init/network-config.yaml` | Network configuration (optional) |

### Examples

| File | Purpose |
|------|---------|
| `examples/simple.tf` | Basic single VM example |
| `examples/advanced.tf` | Complete feature demonstration |
| `examples/kubernetes-cluster.tf` | Multi-node Kubernetes cluster |

### Documentation

| File | Purpose |
|------|---------|
| `README.md` | Complete module documentation |
| `QUICKSTART.md` | This file - quick reference |

## 5-Minute Setup

### Step 1: Clone and Setup

```bash
cd /home/voodoo/Documents/Repositories/proxmox_virtual_environment_vm

# Copy configuration templates
cp providers.tf.example providers.tf
cp terraform.tfvars.example terraform.tfvars
```

### Step 2: Configure Proxmox Provider

Edit `providers.tf`:

```hcl
variable "proxmox_endpoint" {
  default = "https://192.168.1.50:8006"  # Your Proxmox IP
}

variable "proxmox_api_token" {
  default = "terraform@pve!tokenid=uuid"  # Your API token
}
```

### Step 3: Configure VM Variables

Edit `terraform.tfvars`:

```hcl
proxmox_node      = "proxmox-01"  # Your Proxmox node name
vm_name           = "ubuntu-test"
vm_id             = 100
cloud_image_url   = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

cloud_init_variables = {
  hostname = "ubuntu-test"
  username = "ubuntu"
  ssh_keys = ["ssh-rsa AAAA..."]  # Your SSH public key
}

ipv4_address = "192.168.1.100"
ipv4_gateway = "192.168.1.1"
```

### Step 4: Deploy

```bash
terraform init
terraform plan
terraform apply
```

### Step 5: Connect

```bash
# After VM is created and has booted
ssh ubuntu@192.168.1.100
```

## Common Use Cases

### Deploy Single VM

```hcl
module "web_server" {
  source = "./"
  
  proxmox_node    = "proxmox-01"
  vm_name         = "web-01"
  vm_id           = 100
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
  
  cpu_cores = 4
  memory_mb = 8192
  
  ipv4_address = "192.168.1.100"
  ipv4_gateway = "192.168.1.1"
}
```

### Deploy Multiple VMs

```hcl
module "vms" {
  for_each = {
    web-01 = { vm_id = 100, ip = "192.168.1.100" }
    web-02 = { vm_id = 101, ip = "192.168.1.101" }
  }
  
  source         = "./"
  proxmox_node   = "proxmox-01"
  vm_name        = each.key
  vm_id          = each.value.vm_id
  ipv4_address   = each.value.ip
  ipv4_gateway   = "192.168.1.1"
}
```

### Deploy with Custom Packages

```hcl
cloud_init_variables = {
  hostname = "dev-vm"
  packages = [
    "curl",
    "git",
    "docker.io",
    "python3-pip"
  ]
  runcmd = [
    "apt-get update",
    "apt-get install -y nodejs",
    "systemctl enable docker"
  ]
}
```

## Key Variables Reference

### Required

- `proxmox_node` - Proxmox node name
- `vm_name` - VM hostname
- `vm_id` - Unique VM ID (100-999999999)
- `cloud_image_url` - Cloud image download URL

### Network

- `ipv4_address` - Static IP (empty = DHCP)
- `ipv4_gateway` - Default gateway
- `ipv4_netmask` - Network mask in CIDR (default: 24)

### Resources

- `cpu_cores` - CPU cores (default: 2)
- `memory_mb` - RAM in MB (default: 2048)
- `disk_size_gb` - Boot disk size (default: 40)
- `disk_ssd` - Use SSD storage (default: false)

### Cloud-init

- `hostname` - VM hostname
- `username` - Default user
- `ssh_keys` - SSH public keys
- `packages` - Packages to install
- `runcmd` - Commands to run on boot

## Outputs

After `terraform apply`, access outputs:

```bash
terraform output vm_id              # VM ID
terraform output ssh_connection_string  # SSH command
terraform output ipv4_address       # IP address
```

## Troubleshooting

### Issue: "Could not download cloud image"

```bash
# Check cloud image URL is accessible
curl -I https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img
```

### Issue: "Module not found"

```bash
# Ensure providers are configured
terraform init -upgrade
terraform providers
```

### Issue: Can't SSH to VM

```bash
# Check cloud-init status inside VM (via Proxmox console)
cloud-init status
tail -f /var/log/cloud-init-output.log
```

### Issue: Wrong IP address

```bash
# For DHCP, find assigned IP in Proxmox console
# For static IP, verify no conflicts:
ping 192.168.1.100
```

## Common Commands

```bash
# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Preview changes
terraform plan

# Create resources
terraform apply

# Show state
terraform state list
terraform state show module.vm_name

# Destroy resources
terraform destroy

# View outputs
terraform output

# Refresh state
terraform refresh
```

## Next Steps

1. **See Full Documentation**: Read [README.md](README.md)
2. **Review Examples**: Check [examples/](examples/) directory
3. **Customize Cloud-init**: Edit [cloud-init/user-data.tpl](cloud-init/user-data.tpl)
4. **Add to Git**: Commit `main.tf`, `variables.tf`, `outputs.tf`
5. **Use Remote State**: Configure Terraform backend for teams

## Supported Cloud Images

- **Ubuntu**: https://cloud-images.ubuntu.com/releases/
- **Debian**: https://cloud.debian.org/images/debian-cloud/
- **CentOS**: https://cloud.centos.org/
- **Rocky Linux**: https://rockylinux.org/download/
- **AlmaLinux**: https://mirrors.almalinux.org/

Example URLs:
- `https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img`
- `https://cloud.debian.org/images/cloud/bullseye/latest/debian-11-genericcloud-amd64.qcow2`

## Module Structure

```
proxmox_virtual_environment_vm/
├── main.tf                          # Main module
├── variables.tf                     # Input variables
├── outputs.tf                       # Output values
├── versions.tf                      # Provider versions
├── terraform.tfvars.example         # Example values
├── providers.tf.example             # Provider config example
├── README.md                        # Full documentation
├── QUICKSTART.md                    # This file
├── cloud-init/
│   ├── user-data.tpl               # Cloud-init template
│   └── network-config.yaml          # Network config
├── examples/
│   ├── simple.tf                    # Basic example
│   ├── advanced.tf                  # Advanced example
│   ├── kubernetes-cluster.tf        # K8s example
│   └── README.md                    # Example docs
└── .gitignore                       # Git ignore rules
```

## Best Practices

1. **Use SSH Keys**: Always configure SSH keys instead of passwords
2. **Enable Guest Agent**: Install `qemu-guest-agent` for better integration
3. **Use Tags**: Tag VMs for easy filtering and management
4. **Keep Images Updated**: Regularly check for newer cloud images
5. **Use State Locking**: Enable remote state backend for team collaboration
6. **Test First**: Use simple example before production deployment
7. **Document Changes**: Keep cloud-init templates documented
8. **Backup State**: Regularly backup Terraform state files

## Additional Resources

- [Terraform Documentation](https://www.terraform.io/docs)
- [Proxmox API Documentation](https://pve.proxmox.com/wiki/Proxmox_VE_API2)
- [bpg/proxmox Provider](https://github.com/bpg/terraform-provider-proxmox)
- [Cloud-init Documentation](https://cloud-init.io/)

---

**Ready to deploy?** Start with `examples/simple.tf` for a quick test!
