# Proxmox VM Module Examples

This directory contains practical examples of using the Proxmox Virtual Environment VM module.

## Examples Included

### 1. Simple Example (`simple.tf`)

A minimal configuration to quickly get started with a basic Ubuntu VM.

**Features:**
- Single VM deployment
- DHCP networking
- SSH key authentication
- Minimal cloud-init configuration

**Use case:** Quick testing and learning

```bash
cd examples
terraform init
terraform apply -var-file=../terraform.tfvars
```

### 2. Advanced Example (`advanced.tf`)

A comprehensive configuration demonstrating all module features.

**Features:**
- Static IP configuration
- Multiple network interfaces
- Additional storage disks (SSD + HDD)
- Extensive cloud-init setup
- Docker installation and configuration
- Monitoring tools
- Security hardening
- Multiple SSH keys

**Use case:** Production deployment with full customization

### 3. Kubernetes Cluster Example (`kubernetes-cluster.tf`)

Deploy a complete Kubernetes cluster (control-plane + workers).

**Features:**
- Multi-node deployment using `for_each`
- Kubernetes 1.28 setup
- containerd runtime
- Control plane initialization
- Worker node joining
- Flannel networking

**Use case:** Kubernetes cluster provisioning

## Getting Started

### Prerequisites

1. Configure your provider credentials:

```bash
# Copy and edit the provider configuration
cp ../providers.tf.example providers.tf

# Edit with your Proxmox credentials
vim providers.tf
```

2. Create a terraform variables file:

```bash
# Use the example as a template
cp ../terraform.tfvars.example terraform.tfvars

# Edit with your values
vim terraform.tfvars
```

3. Update SSH keys in the example:

```bash
# Replace the SSH key placeholder with your public key
grep -r "ssh-rsa AAAAB3NzaC1yc2E" *.tf
```

### Running an Example

```bash
# Navigate to examples directory
cd examples

# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Apply configuration
terraform apply

# View outputs
terraform output
```

### Cleanup

```bash
# Destroy all created resources
terraform destroy
```

## Customization Tips

### Adding More Packages

Edit the `packages` list in `cloud_init_variables`:

```hcl
packages = [
  "curl",
  "git",
  "vim",
  "docker.io",
  "nodejs"
]
```

### Changing Network Configuration

Modify network settings:

```hcl
ipv4_address = "192.168.1.100"
ipv4_gateway = "192.168.1.1"
ipv4_netmask = 24  # /24 subnet
```

### Adding Custom Run Commands

Extend `runcmd` list:

```hcl
runcmd = [
  "apt-get update",
  "apt-get install -y custom-package",
  "systemctl enable custom-service"
]
```

### Scaling with `for_each`

Quickly deploy multiple VMs:

```hcl
locals {
  vms = {
    web-01 = { vm_id = 101, ip = "192.168.1.101" }
    web-02 = { vm_id = 102, ip = "192.168.1.102" }
    db-01  = { vm_id = 110, ip = "192.168.1.110" }
  }
}

module "vms" {
  for_each = local.vms
  source   = "../"
  
  vm_name      = each.key
  vm_id        = each.value.vm_id
  ipv4_address = each.value.ip
  # ... other config
}
```

## Troubleshooting

### Module Not Found

If you get "module not found":

```bash
# Ensure you're in the examples directory and the parent directory exists
pwd
cd examples
ls -la ../main.tf
```

### Provider Issues

Check provider configuration:

```bash
terraform init -upgrade
terraform providers
```

### Cloud-init Not Running

Check logs in the VM:

```bash
ssh ubuntu@<vm-ip>
cloud-init status
cloud-init logs
tail -f /var/log/cloud-init-output.log
```

### SSH Key Issues

Ensure key permissions:

```bash
chmod 600 ~/.ssh/private_key
ssh -v ubuntu@<vm-ip>
```

## Next Steps

1. **Monitor VMs**: Use Proxmox UI or Terraform outputs
2. **Add ansible**: Automate post-deployment configuration
3. **CI/CD Integration**: Use in GitHub Actions/GitLab CI
4. **State Management**: Use remote backend for production

## Related Documentation

- [Proxmox Provider Documentation](https://github.com/bpg/terraform-provider-proxmox)
- [Terraform for_each Documentation](https://www.terraform.io/language/meta-arguments/for_each)
- [Cloud-init Documentation](https://cloud-init.io/)
- [Kubernetes Installation](https://kubernetes.io/docs/setup/)
