variable "prefix" {
  description = "Short name used in every resource name."
  type        = string
  default     = "cao-ws2"
}

variable "location" {
  description = "Azure region. It must be the region of your image."
  type        = string
  default     = "westeurope"
}

variable "owner" {
  description = "Your GitHub username, used in tags and resource group names."
  type        = string
}

variable "image_name" {
  description = "Name of the managed image built by Packer, in rg-cao-images-<owner>."
  type        = string
  default     = "img-cao-web-v1"
}

variable "admin_username" {
  description = "Administrator account on every instance."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to your SSH public key."
  type        = string
  default     = "~/.ssh/cao_lab.pub"
}

variable "vm_size" {
  description = "Size of every instance. B-series only: student credit."
  type        = string
  default     = "Standard_B1s"

  validation {
    condition     = contains(["Standard_B1s", "Standard_B1ms", "Standard_B2s"], var.vm_size)
    error_message = "Use Standard_B1s, Standard_B1ms or Standard_B2s."
  }
}

variable "zones" {
  description = "Availability zones the scale set spreads over."
  type        = list(string)
  default     = ["1", "2", "3"]
}

# TODO Part B: variable "instances"
#   number, default 3, with a validation: at least 2 (one instance is not
#   highly available) and at most 4 (student vCPU quota).
