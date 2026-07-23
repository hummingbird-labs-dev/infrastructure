module "lxc" {
  source   = "../../modules/proxmox-lxc"
  for_each = local.lxc_containers

  vmid             = each.value.vmid
  hostname         = each.value.hostname
  target_node      = local.target_node
  ostemplate       = each.value.ostemplate
  initial_password = var.lxc_container_password
  memory           = each.value.memory
  ip_address       = each.value.ip_address
  gateway          = local.lan_gateway
  network_bridge   = local.network_bridge
  storage          = local.storage
  rootfs_size      = each.value.rootfs_size
  nesting_enabled  = each.value.nesting_enabled
  ssh_public_key   = var.ssh_pub_key
}

module "cloud_init_vm" {
  source   = "../../modules/proxmox-cloud-init-vm"
  for_each = local.kubernetes_nodes

  vmid           = each.value.vmid
  name           = each.key
  target_node    = local.target_node
  clone_source   = var.cloud_init_vm_clone_source
  ip_address     = each.value.ip_address
  gateway        = local.lan_gateway
  memory         = 4096
  cpu_cores      = 2
  cpu_sockets    = 2
  network_bridge = local.network_bridge
  storage        = local.storage
  disk_size      = "32G"
  ssh_public_key = var.ssh_pub_key
}
