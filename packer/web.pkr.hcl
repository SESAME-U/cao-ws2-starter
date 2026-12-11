# Workshop 2, Part A: the web server image.
# Packer starts a temporary VM from Ubuntu 24.04, runs the Ansible role on it,
# generalises it, captures it as a managed image, then deletes the VM.
# Run it with: make image

packer {
  required_plugins {
    azure = {
      source  = "github.com/hashicorp/azure"
      version = "~> 2"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "~> 1"
    }
  }
}

variable "owner" {
  type        = string
  description = "Your GitHub username, as in infra/terraform.tfvars."
}

variable "location" {
  type    = string
  default = "westeurope"
}

variable "image_version" {
  type        = string
  default     = "1"
  description = "Goes into the image name and onto the page."
}

locals {
  image_name     = "img-cao-web-v${var.image_version}"
  resource_group = "rg-cao-images-${var.owner}"
}

# TODO source "azure-arm" "web"
#   - authenticate with your az login: use_azure_cli_auth
#   - location from the variable, build VM size Standard_B2s
#   - Linux, from Canonical / ubuntu-24_04-lts / server
#   - capture a managed image named local.image_name in local.resource_group
#   - tags: course, owner, image_version

# TODO build
#   - sources: the azure-arm source above
#   - provisioner "ansible": playbook ../ansible/image.yml, use_proxy = false,
#     and pass web_image_version=<image_version> as an extra variable
#   - provisioner "shell", LAST: the waagent deprovision step from the handout
