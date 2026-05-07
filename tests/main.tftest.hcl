# Terraform Module Tests (Terraform 1.6.0+)
# Run with: terraform test

run "basic_module" {
  command = plan

  variables {
    proxmox_node    = "test-node"
    vm_name         = "basic-vm"
    vm_id           = 100
    cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.name == "basic-vm"
    error_message = "VM name should be 'basic-vm'"
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.vm_id == 100
    error_message = "VM ID should be 100"
  }
}

run "custom_cpu_memory" {
  command = plan

  variables {
    proxmox_node    = "test-node"
    vm_name         = "custom-vm"
    vm_id           = 101
    cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
    cpu_cores       = 4
    memory_mb       = 8192
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.cpu[0].cores == 4
    error_message = "CPU cores should be 4"
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.memory[0].dedicated == 8192
    error_message = "Memory should be 8192 MB"
  }
}

run "static_ipv4_network" {
  command = plan

  variables {
    proxmox_node    = "test-node"
    vm_name         = "network-vm"
    vm_id           = 102
    cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
    ipv4_address    = "192.168.1.100"
    ipv4_gateway    = "192.168.1.1"
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.initialization[0].ip_config[0].ipv4[0].address == "192.168.1.100/24"
    error_message = "IPv4 address should be 192.168.1.100/24"
  }
}

run "dhcp_network" {
  command = plan

  variables {
    proxmox_node    = "test-node"
    vm_name         = "dhcp-vm"
    vm_id           = 103
    cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
    ipv4_address    = ""
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.initialization[0].ip_config[0].ipv4[0].address == "dhcp"
    error_message = "IPv4 should use DHCP when address is empty"
  }
}

run "storage_configuration" {
  command = plan

  variables {
    proxmox_node    = "test-node"
    vm_name         = "storage-vm"
    vm_id           = 104
    cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
    disk_size_gb    = 100
    disk_ssd        = true
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.disk[0].size == 100
    error_message = "Boot disk size should be 100 GB"
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.disk[0].ssd == true
    error_message = "Boot disk should use SSD"
  }
}

run "additional_disks" {
  command = plan

  variables {
    proxmox_node    = "test-node"
    vm_name         = "multi-disk-vm"
    vm_id           = 105
    cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

    additional_disks = [
      {
        datastore_id = "local-lvm"
        interface    = "scsi1"
        size_gb      = 200
        ssd          = true
      }
    ]
  }

  assert {
    condition     = length(proxmox_virtual_environment_vm.cloud_vm.disk) >= 2
    error_message = "Should have at least 2 disks (boot + additional)"
  }
}

run "cloud_init_template" {
  command = plan

  variables {
    proxmox_node    = "test-node"
    vm_name         = "cloud-init-vm"
    vm_id           = 106
    cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

    cloud_init_variables = {
      hostname = "cloud-init-vm"
      username = "ubuntu"
      packages = ["curl", "git"]
    }
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.initialization[0].user_data_file_id == proxmox_virtual_environment_file.cloud_init_user_data.id
    error_message = "Cloud-init file should be referenced in initialization"
  }
}

run "multiple_network_interfaces" {
  command = plan

  variables {
    proxmox_node    = "test-node"
    vm_name         = "multi-nic-vm"
    vm_id           = 107
    cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

    network_devices = [
      {
        bridge = "vmbr0"
        model  = "virtio"
      },
      {
        bridge = "vmbr1"
        model  = "virtio"
      }
    ]
  }

  assert {
    condition     = length(proxmox_virtual_environment_vm.cloud_vm.network_device) == 2
    error_message = "Should have 2 network interfaces"
  }
}

run "vm_lifecycle_settings" {
  command = plan

  variables {
    proxmox_node         = "test-node"
    vm_name              = "lifecycle-vm"
    vm_id                = 108
    cloud_image_url      = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"
    start_after_creation = true
  }

  assert {
    condition     = proxmox_virtual_environment_vm.cloud_vm.started == true
    error_message = "VM should be started after creation"
  }
}
