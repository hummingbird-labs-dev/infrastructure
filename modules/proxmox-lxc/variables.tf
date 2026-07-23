variable "vmid" { type = number }
variable "hostname" { type = string }
variable "target_node" { type = string }
variable "ostemplate" { type = string }
variable "memory" { type = number }
variable "ip_address" { type = string }
variable "gateway" { type = string }
variable "network_bridge" { type = string }
variable "storage" { type = string }
variable "rootfs_size" { type = string }
variable "ssh_public_key" { type = string }

variable "initial_password" {
  type      = string
  sensitive = true
}

variable "nesting_enabled" {
  type    = bool
  default = false
}
