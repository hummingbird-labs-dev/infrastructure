variable "vmid" {
  description = "Proxmox VMID of the virtual machine."
  type        = number
}

variable "name" {
  description = "Virtual machine name."
  type        = string
}

variable "target_node" {
  description = "Proxmox node on which to create the virtual machine."
  type        = string
}

variable "clone_source" {
  description = "Proxmox cloud-init template to clone."
  type        = string
}

variable "ip_address" {
  description = "Static IPv4 address in CIDR notation."
  type        = string
}

variable "gateway" {
  description = "IPv4 default gateway."
  type        = string
}

variable "memory" {
  description = "Memory in MiB."
  type        = number
}

variable "cpu_cores" {
  description = "CPU cores per socket."
  type        = number
}

variable "cpu_sockets" {
  description = "Number of CPU sockets."
  type        = number
}

variable "network_bridge" {
  description = "Proxmox network bridge."
  type        = string
}

variable "storage" {
  description = "Proxmox storage for the system and cloud-init disks."
  type        = string
}

variable "disk_size" {
  description = "System disk size, e.g. 32G."
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key injected via cloud-init."
  type        = string
}
