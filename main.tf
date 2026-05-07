# Terraform module for Proxmox Virtual Environment VM from Cloud Image

# Data source to get the cloud image
# This example uses a publicly available Ubuntu cloud image
data "http" "cloud_image" {
  url = var.cloud_image_url

  request_headers = {
    Accept = "application/octet-stream"
  }
}

# Local file to store the downloaded cloud image
resource "local_file" "cloud_image" {
  content  = data.http.cloud_image.response_body
  filename = "${var.storage_location}/cloud-image-${var.vm_name}.img"

  depends_on = [data.http.cloud_image]
}

# Create the VM from cloud image
resource "proxmox_virtual_environment_vm" "cloud_vm" {
  name      = var.vm_name
  node_name = var.proxmox_node
  vm_id     = var.vm_id

  # CPU Configuration
  cpu {
    cores   = var.cpu_cores
    sockets = var.cpu_sockets
    type    = var.cpu_type
  }

  # Memory Configuration
  memory {
    dedicated = var.memory_mb
    floating  = var.memory_floating
  }

  # BIOS/EFI Configuration
  bios = var.bios_type

  # Network Configuration
  dynamic "network_device" {
    for_each = var.network_devices
    content {
      bridge = network_device.value.bridge
      model  = network_device.value.model
    }
  }

  # Storage Configuration - Boot disk from cloud image
  scsi_hardware = var.scsi_hardware

  disk {
    datastore_id = var.storage_datastore
    interface    = "scsi0"
    size         = var.disk_size_gb
    ssd          = var.disk_ssd

    # Use cloud image as source if importing
    import {
      source = local_file.cloud_image.filename
      format = var.image_format
    }
  }

  # Additional disks if specified
  dynamic "disk" {
    for_each = var.additional_disks
    content {
      datastore_id = disk.value.datastore_id
      interface    = disk.value.interface
      size         = disk.value.size_gb
      ssd          = disk.value.ssd
    }
  }

  # Cloud-init Configuration
  initialization {
    datastore_id = var.storage_datastore

    # User data for cloud-init (embedded)
    user_data_file_id = local_file.cloud_init_user_data.id

    # Network configuration
    ip_config {
      ipv4 {
        address = var.ipv4_address != "" ? "${var.ipv4_address}/${var.ipv4_netmask}" : "dhcp"
        gateway = var.ipv4_gateway
      }

      ipv6 {
        address = var.ipv6_address != "" ? "${var.ipv6_address}/${var.ipv6_netmask}" : "auto"
        gateway = var.ipv6_gateway
      }
    }
  }

  # Ensure the cloud-init data is available before VM creation
  depends_on = [proxmox_virtual_environment_file.cloud_init_user_data]

  # VM options
  vga {
    type = var.vga_type
  }

  # Start the VM after creation
  started = var.start_after_creation

  # Lifecycle management
  lifecycle {
    ignore_changes = [
      network_device,
      disk,
      initialization
    ]
  }
}

# Cloud-init user data configuration via local file
locals {
  cloud_init_data = base64encode(templatefile("${path.module}/cloud-init/user-data.tpl", merge(
    {
      hostname = var.cloud_init_variables["hostname"] != null ? var.cloud_init_variables["hostname"] : var.vm_name
      username = var.cloud_init_variables["username"] != null ? var.cloud_init_variables["username"] : "ubuntu"
      ssh_keys = var.cloud_init_variables["ssh_keys"] != null ? var.cloud_init_variables["ssh_keys"] : []
      packages = var.cloud_init_variables["packages"] != null ? var.cloud_init_variables["packages"] : []
      runcmd   = var.cloud_init_variables["runcmd"] != null ? var.cloud_init_variables["runcmd"] : []
    }
  )))
}

# Cloud-init file stored locally
resource "local_file" "cloud_init_user_data" {
  filename = "${var.storage_location}/user-data-${var.vm_name}.yaml"
  content  = base64decode(local.cloud_init_data)
}
