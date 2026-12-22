resource "proxmox_lxc" "this" {
  vmid         = var.vmid
  hostname     = var.hostname
  target_node  = var.target_node
  ostemplate   = var.ostemplate
  password     = var.initial_password
  memory       = var.memory
  cores        = var.cores
  description  = var.description
  unprivileged = true
  onboot       = true
  start        = true

  network {
    ip     = var.ip_address
    gw     = var.gateway
    name   = "eth0"
    bridge = var.network_bridge
  }

  rootfs {
    storage = var.storage
    size    = var.rootfs_size
  }

  dynamic "features" {
    for_each = var.nesting_enabled || var.keyctl_enabled ? [true] : []
    content {
      nesting = var.nesting_enabled
      keyctl  = var.keyctl_enabled
    }
  }

  ssh_public_keys = var.ssh_public_key
}
