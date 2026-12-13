locals {
  target_node    = var.proxmox_target_node
  lan_gateway    = var.lan_gateway
  network_bridge = var.network_bridge
  storage        = var.proxmox_storage

  lxc_containers = {
    home-assistant-edge = {
      vmid       = 2001, hostname = "home-assistant-edge", ip_address = var.lxc_ip_addresses["home-assistant-edge"]
      ostemplate = var.lxc_os_templates["ubuntu"], memory = 512, rootfs_size = "2G", nesting_enabled = false
    }
    github-runner1 = {
      vmid       = 101, hostname = "github-runner1", ip_address = var.lxc_ip_addresses["github-runner1"]
      ostemplate = var.lxc_os_templates["ubuntu"], memory = 512, rootfs_size = "4G", nesting_enabled = false
    }
    github-runner2 = {
      vmid       = 102, hostname = "github-runner2", ip_address = var.lxc_ip_addresses["github-runner2"]
      ostemplate = var.lxc_os_templates["ubuntu"], memory = 512, rootfs_size = "4G", nesting_enabled = false
    }
    monitoring1 = {
      vmid       = 103, hostname = "monitoring1", ip_address = var.lxc_ip_addresses["monitoring1"]
      ostemplate = var.lxc_os_templates["ubuntu"], memory = 512, rootfs_size = "16G", nesting_enabled = false
    }
    container-registry1 = {
      vmid       = 104, hostname = "container-registry1", ip_address = var.lxc_ip_addresses["container-registry1"]
      ostemplate = var.lxc_os_templates["ubuntu"], memory = 512, rootfs_size = "64G", nesting_enabled = true
    }
  }

  kubernetes_nodes = {
    k8s-master = { vmid = 120, ip_address = var.cloud_init_vm_ip_addresses["k8s-master"] }
    k8s-node-1 = { vmid = 121, ip_address = var.cloud_init_vm_ip_addresses["k8s-node-1"] }
    k8s-node-2 = { vmid = 122, ip_address = var.cloud_init_vm_ip_addresses["k8s-node-2"] }
    k8s-node-3 = { vmid = 123, ip_address = var.cloud_init_vm_ip_addresses["k8s-node-3"] }
  }
}
