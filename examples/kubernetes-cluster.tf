# Kubernetes Cluster Example: Deploy k8s cluster on Proxmox VMs
# This example creates a control-plane node and worker nodes

locals {
  k8s_version   = "1.28.0"
  kubeadm_token = "abcdef.0123456789abcdef" # Generate with: kubeadm token generate

  nodes = {
    control-plane = {
      vm_id     = 200
      hostname  = "k8s-cp"
      ipv4_addr = "192.168.1.200"
      cpu_cores = 4
      memory_mb = 8192
      role      = "control-plane"
    }
    worker-01 = {
      vm_id     = 201
      hostname  = "k8s-w1"
      ipv4_addr = "192.168.1.201"
      cpu_cores = 4
      memory_mb = 8192
      role      = "worker"
    }
    worker-02 = {
      vm_id     = 202
      hostname  = "k8s-w2"
      ipv4_addr = "192.168.1.202"
      cpu_cores = 4
      memory_mb = 8192
      role      = "worker"
    }
  }

  # Control plane endpoint
  k8s_api_server = "192.168.1.200:6443"

  # SSH key for all nodes
  ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDr..."
}

# Create control-plane and worker nodes
module "k8s_nodes" {
  for_each = local.nodes

  source = "../"

  proxmox_node    = "proxmox-01"
  cloud_image_url = "https://cloud-images.ubuntu.com/releases/jammy/release/ubuntu-22.04-server-cloudimg-amd64.img"

  vm_name = each.value.hostname
  vm_id   = each.value.vm_id

  cpu_cores    = each.value.cpu_cores
  memory_mb    = each.value.memory_mb
  disk_size_gb = 50

  ipv4_address = each.value.ipv4_addr
  ipv4_gateway = "192.168.1.1"

  # Kubernetes bootstrap script
  cloud_init_variables = {
    hostname = each.value.hostname
    username = "ubuntu"
    ssh_keys = [local.ssh_public_key]

    packages = [
      "apt-transport-https",
      "ca-certificates",
      "curl",
      "gnupg",
      "lsb-release",
      "qemu-guest-agent",
      "containerd"
    ]

    runcmd = concat(
      [
        # Configure containerd
        "mkdir -p /etc/containerd",
        "containerd config default | tee /etc/containerd/config.toml",
        "systemctl enable containerd",
        "systemctl start containerd",

        # Install Kubernetes
        "curl -fsSLo /usr/share/keyrings/kubernetes-archive-keyring.gpg https://dl.k8s.io/apt/doc/apt-key.gpg",
        "echo 'deb [signed-by=/usr/share/keyrings/kubernetes-archive-keyring.gpg] https://apt.kubernetes.io/ kubernetes-xenial main' | tee /etc/apt/sources.list.d/kubernetes.list",
        "apt-get update",
        "apt-get install -y kubelet=1.28.0-00 kubeadm=1.28.0-00 kubectl=1.28.0-00",
        "apt-mark hold kubelet kubeadm kubectl",

        # Enable kubelet
        "systemctl enable kubelet"
      ],
      # Control plane specific commands
      each.value.role == "control-plane" ? [
        "kubeadm init --apiserver-advertise-address=${each.value.ipv4_addr} --pod-network-cidr=10.244.0.0/16 --kubernetes-version=v${local.k8s_version}",
        "mkdir -p /home/ubuntu/.kube",
        "cp /etc/kubernetes/admin.conf /home/ubuntu/.kube/config",
        "chown ubuntu:ubuntu /home/ubuntu/.kube/config",
        "kubectl apply -f https://raw.githubusercontent.com/flannel-io/flannel/master/Documentation/kube-flannel.yml"
        ] : [
        # Worker node join command
        "kubeadm join ${local.k8s_api_server} --token ${local.kubeadm_token} --discovery-token-unsafe-skip-ca-verification"
      ]
    )
  }

  start_after_creation = true
}

# Output connection information
output "k8s_nodes" {
  value = {
    for name, vm in module.k8s_nodes : name => {
      hostname = vm.vm_name
      ip       = vm.ipv4_address
      vm_id    = vm.vm_id
    }
  }
}

output "control_plane_ip" {
  value = "SSH to control plane: ssh ubuntu@${local.nodes.control-plane.ipv4_addr}"
}
