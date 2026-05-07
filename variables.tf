# Terraform Variables for Proxmox VM Module

# Proxmox Provider Configuration
variable "proxmox_node" {
  description = "The target node in Proxmox cluster"
  type        = string
}

variable "storage_datastore" {
  description = "Proxmox datastore ID where VM disks will be stored"
  type        = string
  default     = "local"
}

variable "storage_location" {
  description = "Local filesystem location to temporarily store cloud image"
  type        = string
  default     = "/tmp"
}

# Cloud Image Configuration
variable "cloud_image_url" {
  description = "URL to download the cloud image from (e.g., Ubuntu, Debian cloud images)"
  type        = string
  # Example: https://cloud-images.ubuntu.com/releases/focal/release/ubuntu-20.04-server-cloudimg-amd64.img
}

variable "image_format" {
  description = "Format of the cloud image (qcow2 or raw)"
  type        = string
  default     = "qcow2"
  validation {
    condition     = contains(["qcow2", "raw"], var.image_format)
    error_message = "Image format must be either 'qcow2' or 'raw'."
  }
}

# VM Identity and Configuration
variable "vm_name" {
  description = "Name of the virtual machine"
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9\\-\\.]+$", var.vm_name))
    error_message = "VM name must contain only alphanumeric characters, hyphens, and dots."
  }
}

variable "vm_id" {
  description = "Unique ID for the virtual machine (100-999999999)"
  type        = number
  validation {
    condition     = var.vm_id >= 100 && var.vm_id <= 999999999
    error_message = "VM ID must be between 100 and 999999999."
  }
}

# CPU Configuration
variable "cpu_cores" {
  description = "Number of CPU cores"
  type        = number
  default     = 2
  validation {
    condition     = var.cpu_cores > 0
    error_message = "CPU cores must be greater than 0."
  }
}

variable "cpu_sockets" {
  description = "Number of CPU sockets"
  type        = number
  default     = 1
  validation {
    condition     = var.cpu_sockets > 0
    error_message = "CPU sockets must be greater than 0."
  }
}

variable "cpu_type" {
  description = "CPU type emulation"
  type        = string
  default     = "x86-64-v2-AES"
  # Options: x86-64-v2-AES, kvm64, host, etc.
}

# Memory Configuration
variable "memory_mb" {
  description = "Dedicated memory in MB"
  type        = number
  default     = 2048
  validation {
    condition     = var.memory_mb > 0
    error_message = "Memory must be greater than 0."
  }
}

variable "memory_floating" {
  description = "Floating memory in MB (for balloon)"
  type        = number
  default     = 0
}

# Disk Configuration
variable "disk_size_gb" {
  description = "Size of the boot disk in GB"
  type        = number
  default     = 40
  validation {
    condition     = var.disk_size_gb > 0
    error_message = "Disk size must be greater than 0."
  }
}

variable "disk_ssd" {
  description = "Whether to use SSD for the boot disk"
  type        = bool
  default     = false
}

variable "scsi_hardware" {
  description = "SCSI hardware type"
  type        = string
  default     = "virtio-scsi-pci"
}

# Additional Disks
variable "additional_disks" {
  description = "Additional disks to attach to the VM"
  type = list(object({
    datastore_id = string
    interface    = string
    size_gb      = number
    ssd          = bool
  }))
  default = []
}

# Network Configuration
variable "network_devices" {
  description = "Network devices for the VM"
  type = list(object({
    bridge = string
    model  = string
  }))
  default = [
    {
      bridge = "vmbr0"
      model  = "virtio"
    }
  ]
}

variable "ipv4_address" {
  description = "IPv4 address for the VM (leave empty for DHCP)"
  type        = string
  default     = ""
}

variable "ipv4_netmask" {
  description = "IPv4 netmask in CIDR notation (e.g., 24 for /24)"
  type        = number
  default     = 24
  validation {
    condition     = var.ipv4_netmask >= 0 && var.ipv4_netmask <= 32
    error_message = "IPv4 netmask must be between 0 and 32."
  }
}

variable "ipv4_gateway" {
  description = "IPv4 gateway address"
  type        = string
  default     = ""
}

variable "ipv6_address" {
  description = "IPv6 address for the VM (leave empty for auto)"
  type        = string
  default     = ""
}

variable "ipv6_netmask" {
  description = "IPv6 netmask in CIDR notation (e.g., 64 for /64)"
  type        = number
  default     = 64
  validation {
    condition     = var.ipv6_netmask >= 0 && var.ipv6_netmask <= 128
    error_message = "IPv6 netmask must be between 0 and 128."
  }
}

variable "ipv6_gateway" {
  description = "IPv6 gateway address"
  type        = string
  default     = ""
}

# Display Configuration
variable "vga_type" {
  description = "VGA type for display"
  type        = string
  default     = "serial0"
  # Options: serial0, std, vmware, virtio, etc.
}

# BIOS Configuration
variable "bios_type" {
  description = "BIOS type (bios or ovmf for UEFI)"
  type        = string
  default     = "seabios"
  validation {
    condition     = contains(["seabios", "ovmf"], var.bios_type)
    error_message = "BIOS type must be either 'seabios' or 'ovmf'."
  }
}

# Cloud-init Configuration
variable "cloud_init_variables" {
  description = "Variables to pass to cloud-init user data template"
  type        = map(any)
  default = {
    hostname  = ""
    username  = "ubuntu"
    ssh_keys  = []
    packages  = []
    runcmd    = []
  }
}

variable "include_network_config" {
  description = "Whether to include network configuration with cloud-init"
  type        = bool
  default     = false
}

# VM Lifecycle Configuration
variable "start_after_creation" {
  description = "Whether to start the VM after creation"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags for the VM"
  type        = list(string)
  default     = []
}
