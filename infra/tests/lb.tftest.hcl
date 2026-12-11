# Autograder, Workshop 2: the load balancer in front of the scale set.
# Runs without Azure: the azurerm provider is mocked, nothing is created.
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

run "load_balancer" {
  command = apply

  assert {
    condition     = azurerm_lb.web.sku == "Standard" && azurerm_public_ip.lb.sku == "Standard" && azurerm_public_ip.lb.allocation_method == "Static"
    error_message = "The load balancer and its public IP must use the Standard SKU, the IP Static."
  }

  assert {
    condition     = azurerm_lb.web.frontend_ip_configuration[0].name == "public" && azurerm_lb.web.frontend_ip_configuration[0].public_ip_address_id == azurerm_public_ip.lb.id
    error_message = "azurerm_lb.web needs one frontend_ip_configuration named \"public\" on azurerm_public_ip.lb."
  }

  assert {
    condition     = azurerm_lb_backend_address_pool.web.loadbalancer_id == azurerm_lb.web.id
    error_message = "azurerm_lb_backend_address_pool.web must belong to azurerm_lb.web."
  }

  assert {
    condition     = azurerm_lb_probe.http.protocol == "Http" && azurerm_lb_probe.http.port == 80 && azurerm_lb_probe.http.request_path == "/" && azurerm_lb_probe.http.interval_in_seconds == 5
    error_message = "azurerm_lb_probe.http must be an Http probe on port 80, path \"/\", every 5 seconds."
  }

  assert {
    condition     = azurerm_lb_rule.http.protocol == "Tcp" && azurerm_lb_rule.http.frontend_port == 80 && azurerm_lb_rule.http.backend_port == 80
    error_message = "azurerm_lb_rule.http must forward Tcp 80 to 80."
  }

  assert {
    condition     = azurerm_lb_rule.http.probe_id == azurerm_lb_probe.http.id && contains(azurerm_lb_rule.http.backend_address_pool_ids, azurerm_lb_backend_address_pool.web.id) && azurerm_lb_rule.http.frontend_ip_configuration_name == "public"
    error_message = "azurerm_lb_rule.http must use the frontend \"public\", the probe and the backend pool."
  }
}
