resource "proxmox_vm_qemu" "this" {
  vmid        = var.vmid
  name        = var.name
  target_node = var.target_node
  clone       = var.clone_source
  full_clone  = true
  boot        = "order=scsi0"
  scsihw      = "virtio-scsi-pci"
  os_type     = "cloud-init"

  serial {
    id   = 0
    type = "socket"
  }

  ipconfig0 = "ip=${var.ip_address},gw=${var.gateway}"
  memory    = var.memory

  cpu {
    cores   = var.cpu_cores
    sockets = var.cpu_sockets
  }

  network {
    id     = 0
    model  = "virtio"
    bridge = var.network_bridge
  }

  disks {
    scsi {
      scsi0 {
        disk {
          storage = var.storage
          size    = var.disk_size
        }
      }
    }
    ide {
      ide2 {
        cloudinit {
          storage = var.storage
        }
      }
    }
  }

  sshkeys = var.ssh_public_key
}
