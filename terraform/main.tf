terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.85"
    }
  }
}

variable "proxmox_token" {
  type      = string
  sensitive = true
}

provider "proxmox" {
  endpoint  = "https://192.168.1.20:8006/"
  api_token = var.proxmox_token
  insecure  = true
}

# One VM per name. The for_each key stays stable when other settings change.
locals {
  web_vms = toset(["blog-dev", "blog-test", "blog-staging", "blog-prod"])
}

# blog-dev was web-01 (VMID 104), blog-test was web-02 (VMID 105),
# blog-staging was blog-uat (VMID 107).
# One moved block renames one address. Without these, Terraform would
# destroy those VMs and create them again.
moved {
  from = proxmox_virtual_environment_vm.web["web-01"]
  to   = proxmox_virtual_environment_vm.web["blog-dev"]
}

moved {
  from = proxmox_virtual_environment_vm.web["web-02"]
  to   = proxmox_virtual_environment_vm.web["blog-test"]
}

moved {
  from = proxmox_virtual_environment_vm.web["blog-uat"]
  to   = proxmox_virtual_environment_vm.web["blog-staging"]
}

resource "proxmox_virtual_environment_vm" "web" {
  # One instance of this block for each name in web_vms.
  for_each  = local.web_vms
  name      = each.value
  node_name = "pve"
  # Start the VM as soon as it is created.
  started   = true
  clone {
    vm_id = 9000
  }

  initialization {
    user_account {
      username = "ubuntu"
      keys     = [trimspace(file("~/.ssh/id_ed25519.pub"))]
    }

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }
  }
}
