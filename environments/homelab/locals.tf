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
    # VMIDs 102-104 are skipped: retired containers (for example the old registry, 104) may
    # still exist, stopped, on the Proxmox host.
    infisical = {
      vmid            = 105
      memory          = 4096
      cores           = 2
      rootfs_size     = "16G"
      nesting_enabled = true
      keyctl_enabled  = false # root@pam only; see docs/lxc-services.md
      description     = "Infisical secrets manager (Docker Compose). Managed by Terraform."
    }
    registry = {
      vmid            = 106
      memory          = 1024
      cores           = 1
      rootfs_size     = "40G"
      nesting_enabled = true
      keyctl_enabled  = false # root@pam only; see docs/lxc-services.md
      description     = "Private container and Helm OCI registry (Docker Compose). Managed by Terraform."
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
