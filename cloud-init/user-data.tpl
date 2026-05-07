#cloud-config
# Cloud-init configuration for Proxmox VM

# Hostname configuration
hostname: ${hostname != "" ? hostname : vm_name}
fqdn: ${hostname != "" ? hostname : vm_name}.local

# Update system packages
apt:
  preserve_sources_list: true
  update: true
  upgrade: true

# Install additional packages
%{ if length(packages) > 0 ~}
packages:
%{ for pkg in packages ~}
  - ${pkg}
%{ endfor ~}
%{ endif ~}

# SSH configuration
ssh:
  enabled: true
  port: 22

# User management
users:
  - default
  - name: ${username}
    sudo: 'ALL=(ALL) NOPASSWD:ALL'
    shell: /bin/bash
    groups: [adm, wheel, docker]
    %{ if length(ssh_keys) > 0 ~}
    ssh_authorized_keys:
    %{ for key in ssh_keys ~}
      - ${key}
    %{ endfor ~}
    %{ endif ~}

# Disable password authentication
disable_root: true

# Run custom commands
%{ if length(runcmd) > 0 ~}
runcmd:
%{ for cmd in runcmd ~}
  - ${cmd}
%{ endfor ~}
%{ endif ~}

# Power configuration
power_state:
  mode: poweroff
  message: Shutting down after cloud-init
  timeout: 120
  condition: False  # Set to True to shutdown after boot for image customization
