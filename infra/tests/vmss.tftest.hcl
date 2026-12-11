# Autograder, Workshop 2: the scale set, from the Packer image, over three zones.
# Editing this file does not change your grade: the instructor's copy is used.

mock_provider "azurerm" {
  # Mocked resources still go through the provider's checks, which expect
  # real Azure resource IDs: give each referenced resource a valid-looking one.
  mock_resource "azurerm_subnet" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet/subnets/snet"
    }
  }
  mock_resource "azurerm_network_security_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/networkSecurityGroups/nsg"
    }
  }
  mock_resource "azurerm_public_ip" {
    defaults = {
      id         = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/publicIPAddresses/pip"
      ip_address = "20.30.40.50"
    }
  }
  mock_resource "azurerm_lb" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/loadBalancers/lb"
    }
  }
  mock_resource "azurerm_lb_backend_address_pool" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/loadBalancers/lb/backendAddressPools/web"
    }
  }
  mock_resource "azurerm_lb_probe" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/loadBalancers/lb/probes/http"
    }
  }
  mock_resource "azurerm_lb_rule" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/loadBalancers/lb/loadBalancingRules/http"
    }
  }
  mock_data "azurerm_image" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/images/img-cao-web-v1"
    }
  }
}

variables {
  owner               = "student"
  ssh_public_key_path = "./tests/fixtures/test_key.pub"
}

run "scale_set" {
  command = apply

  assert {
    condition     = azurerm_linux_virtual_machine_scale_set.web.instances == 3 && azurerm_linux_virtual_machine_scale_set.web.sku == "Standard_B1s"
    error_message = "The scale set must run var.instances (default 3) instances of var.vm_size (default Standard_B1s)."
  }

  assert {
    condition     = toset(azurerm_linux_virtual_machine_scale_set.web.zones) == toset(["1", "2", "3"]) && azurerm_linux_virtual_machine_scale_set.web.zone_balance
    error_message = "Spread the scale set over var.zones (1, 2, 3) with zone_balance = true."
  }

  assert {
    condition     = azurerm_linux_virtual_machine_scale_set.web.source_image_id == data.azurerm_image.web.id && length(azurerm_linux_virtual_machine_scale_set.web.source_image_reference) == 0
    error_message = "Boot from the Packer image: source_image_id = data.azurerm_image.web.id, and no source_image_reference."
  }

  assert {
    condition     = data.azurerm_image.web.name == "img-cao-web-v1" && data.azurerm_image.web.resource_group_name == "rg-cao-images-student"
    error_message = "data.azurerm_image.web must read var.image_name in rg-cao-images-<owner>."
  }

  assert {
    condition     = azurerm_linux_virtual_machine_scale_set.web.custom_data == null
    error_message = "No custom_data: everything is in the image."
  }

  assert {
    condition     = azurerm_linux_virtual_machine_scale_set.web.disable_password_authentication && azurerm_linux_virtual_machine_scale_set.web.admin_username == "azureuser" && azurerm_linux_virtual_machine_scale_set.web.computer_name_prefix == "web"
    error_message = "SSH key only, admin var.admin_username, computer_name_prefix \"web\"."
  }

  assert {
    condition     = contains(azurerm_linux_virtual_machine_scale_set.web.network_interface[0].ip_configuration[0].load_balancer_backend_address_pool_ids, azurerm_lb_backend_address_pool.web.id) && azurerm_linux_virtual_machine_scale_set.web.network_interface[0].ip_configuration[0].subnet_id == azurerm_subnet.web.id
    error_message = "The instances' network interface must be in azurerm_subnet.web and in the backend pool."
  }

  assert {
    condition     = azurerm_linux_virtual_machine_scale_set.web.upgrade_mode == "Rolling" && azurerm_linux_virtual_machine_scale_set.web.health_probe_id == azurerm_lb_probe.http.id && length(azurerm_linux_virtual_machine_scale_set.web.rolling_upgrade_policy) == 1
    error_message = "upgrade_mode \"Rolling\", health_probe_id = the probe, and a rolling_upgrade_policy block."
  }
}

run "two_instances_in_two_zones" {
  command = plan

  variables {
    instances = 2
    zones     = ["1", "2"]
  }

  assert {
    condition     = azurerm_linux_virtual_machine_scale_set.web.instances == 2 && length(azurerm_linux_virtual_machine_scale_set.web.zones) == 2
    error_message = "instances and zones must come from the variables."
  }
}

run "one_instance_is_not_ha" {
  command = plan

  variables {
    instances = 1
  }

  expect_failures = [var.instances]
}

run "too_many_instances" {
  command = plan

  variables {
    instances = 5
  }

  expect_failures = [var.instances]
}
