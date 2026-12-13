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
    monitoring1 = {
      vmid            = 103
      memory          = 512
      rootfs_size     = "16G"
      nesting_enabled = false
    }
    container-registry1 = {
      vmid            = 104
      memory          = 512
      rootfs_size     = "64G"
      nesting_enabled = true
    }
  }

  kubernetes_nodes = {
    k8s-master = { vmid = 120 }
    k8s-node-1 = { vmid = 121 }
    k8s-node-2 = { vmid = 122 }
    k8s-node-3 = { vmid = 123 }
  }
}
