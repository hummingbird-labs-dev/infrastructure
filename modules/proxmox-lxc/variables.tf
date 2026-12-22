variable "vmid" {
  description = "Proxmox VMID of the container."
  type        = number
}

variable "hostname" {
  description = "Container hostname."
  type        = string
}

variable "target_node" {
  description = "Proxmox node on which to create the container."
  type        = string
}

variable "ostemplate" {
  description = "Proxmox LXC template volume."
  type        = string
}

variable "initial_password" {
  description = "Initial root password."
  type        = string
  sensitive   = true
}

variable "memory" {
  description = "Memory in MiB."
  type        = number
}

variable "ip_address" {
  description = "Static IPv4 address in CIDR notation."
  type        = string
}

variable "gateway" {
  description = "IPv4 default gateway."
  type        = string
}

variable "network_bridge" {
  description = "Proxmox network bridge."
  type        = string
}

variable "storage" {
  description = "Proxmox storage for the root filesystem."
  type        = string
}

variable "rootfs_size" {
  description = "Root filesystem size, e.g. 8G."
  type        = string
}

variable "nesting_enabled" {
  description = "Whether to enable the nesting feature, required for container runtimes."
  type        = bool
  default     = false
}

variable "ssh_public_key" {
  description = "SSH public key injected for root."
  type        = string
}

variable "keyctl_enabled" {
  description = "Whether to enable the keyctl feature. Docker needs it, together with nesting, inside an unprivileged container."
  type        = bool
  default     = false
}

variable "cores" {
  description = "Number of CPU cores. Null leaves the provider default untouched."
  type        = number
  default     = null
}

variable "description" {
  description = "Free-text description shown in the Proxmox UI. Null leaves it untouched."
  type        = string
  default     = null
}
