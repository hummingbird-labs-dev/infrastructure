variable "proxmox_api_url" {
  type = string
}

variable "proxmox_api_token_id" {
  type      = string
  sensitive = true
}

variable "proxmox_api_token_secret" {
  type      = string
  sensitive = true
}

variable "ssh_pub_key" {
  type = string
}

variable "lxc_container_password" {
  type      = string
  sensitive = true
}

variable "lxc_ip_addresses" {
  description = "Static IPv4 addresses, in CIDR notation, keyed by LXC container name."
  type        = map(string)
}

variable "lxc_os_templates" {
  description = "Proxmox LXC template volumes keyed by template name."
  type        = map(string)
}

variable "cloud_init_vm_ip_addresses" {
  description = "Static IPv4 addresses, in CIDR notation, keyed by cloud-init VM name."
  type        = map(string)
}

variable "cloud_init_vm_clone_source" {
  description = "Proxmox cloud-init template used as the source for virtual machines."
  type        = string
}

variable "proxmox_target_node" {
  description = "Proxmox node on which to provision resources."
  type        = string
}

variable "lan_gateway" {
  description = "IPv4 default gateway for provisioned resources."
  type        = string
}

variable "network_bridge" {
  description = "Proxmox network bridge connected to provisioned resources."
  type        = string
}

variable "proxmox_storage" {
  description = "Proxmox storage used for provisioned disks and root filesystems."
  type        = string
}

variable "proxmox_tls_insecure" {
  description = "Whether to skip TLS certificate verification for the Proxmox API."
  type        = bool
}
