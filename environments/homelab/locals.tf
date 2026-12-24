locals {
  lxc_containers = {
    external-edge = {
      vmid            = 100
      memory          = 512
      rootfs_size     = "2G"
      nesting_enabled = false
    }
    internal-edge = {
      vmid            = 101
      memory          = 512
      rootfs_size     = "2G"
      nesting_enabled = false
    }
    # Platform services that must not depend on the Kubernetes cluster (see docs/lxc-services.md).
    # Both run Docker Compose, which needs nesting (and usually keyctl, which only root@pam can set: see docs/lxc-services.md).
    # VMID matches the last octet of the IP (102 -> 10.10.1.102). The retired registry was
    # 104; if an old stopped container still holds 102 or 103, remove it first.
    infisical = {
      vmid            = 102
      memory          = 4096
      cores           = 2
      rootfs_size     = "16G"
      nesting_enabled = true
      keyctl_enabled  = false # root@pam only; see docs/lxc-services.md
      description     = "Infisical secrets manager (Docker Compose). Managed by Terraform."
    }
    registry = {
      vmid            = 103
      memory          = 1024
      cores           = 1
      rootfs_size     = "40G"
      nesting_enabled = true
      keyctl_enabled  = false # root@pam only; see docs/lxc-services.md
      description     = "Private container and Helm OCI registry (Docker Compose). Managed by Terraform."
    }
    # Developer workstation outside the Kubernetes cluster (replaces the in-cluster devbox).
    # VMID 104 was the retired registry; check `pct list` that it is free before applying.
    devbox = {
      vmid            = 104
      memory          = 8192
      cores           = 4
      rootfs_size     = "40G"
      nesting_enabled = true
      description     = "Developer workstation (Claude Code, kubectl, gh). Managed by Terraform."
    }
  }

  kubernetes_nodes = {
    k8s-master = { vmid = 120 }
    k8s-node-1 = { vmid = 121 }
    k8s-node-2 = { vmid = 122 }
    k8s-node-3 = { vmid = 123 }
    k8s-node-4 = { vmid = 124, proxmox_node = "proxmox2", clone_source = "ubuntu-cloud-p2" }
    k8s-node-5 = { vmid = 125, proxmox_node = "proxmox2", clone_source = "ubuntu-cloud-p2" }
    k8s-node-6 = { vmid = 126, proxmox_node = "proxmox2", clone_source = "ubuntu-cloud-p2" }
  }
}
