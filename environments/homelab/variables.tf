variable "proxmox_api_url" {
  description = "Proxmox API endpoint URL."
  type        = string
}

variable "proxmox_api_token_id" {
  description = "Proxmox API token ID."
  type        = string
  sensitive   = true
}

variable "proxmox_api_token_secret" {
  description = "Proxmox API token secret."
  type        = string
  sensitive   = true
}

variable "ssh_pub_key" {
  description = "SSH public key injected into containers and virtual machines."
  type        = string
}

variable "lxc_container_password" {
  description = "Initial root password for LXC containers."
  type        = string
  sensitive   = true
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
  description = "Default Proxmox cloud-init template for virtual machines that do not set their own clone_source (see locals.tf)."
  type        = string
}

variable "proxmox_target_node" {
  description = "Default Proxmox node for resources that do not set their own proxmox_node (see locals.tf)."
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
