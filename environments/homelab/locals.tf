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
