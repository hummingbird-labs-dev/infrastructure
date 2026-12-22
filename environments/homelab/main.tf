module "lxc" {
  source   = "../../modules/proxmox-lxc"
  for_each = local.lxc_containers

  vmid             = each.value.vmid
  hostname         = each.key
  target_node      = var.proxmox_target_node
  ostemplate       = var.lxc_os_templates["ubuntu"]
  initial_password = var.lxc_container_password
  memory           = each.value.memory
  ip_address       = var.lxc_ip_addresses[each.key]
  gateway          = var.lan_gateway
  network_bridge   = var.network_bridge
  storage          = var.proxmox_storage
  rootfs_size      = each.value.rootfs_size
  nesting_enabled  = each.value.nesting_enabled
  keyctl_enabled   = lookup(each.value, "keyctl_enabled", false)
  cores            = lookup(each.value, "cores", null)
  description      = lookup(each.value, "description", null)
  ssh_public_key   = var.ssh_pub_key
}

module "cloud_init_vm" {
  source   = "../../modules/proxmox-cloud-init-vm"
  for_each = local.kubernetes_nodes

  vmid           = each.value.vmid
  name           = each.key
  target_node    = lookup(each.value, "proxmox_node", var.proxmox_target_node)
  clone_source   = lookup(each.value, "clone_source", var.cloud_init_vm_clone_source)
  ip_address     = var.cloud_init_vm_ip_addresses[each.key]
  gateway        = var.lan_gateway
  memory         = 4096
  cpu_cores      = 2
  cpu_sockets    = 2
  network_bridge = var.network_bridge
  storage        = var.proxmox_storage
  disk_size      = "32G"
  ssh_public_key = var.ssh_pub_key
}
