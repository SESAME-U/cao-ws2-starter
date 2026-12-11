# TODO Part C: azurerm_linux_virtual_machine_scale_set.web
#
#   - var.instances instances of var.vm_size, spread over var.zones, zone_balance on
#   - computer_name_prefix "web", SSH key only, admin var.admin_username
#   - the Packer image: source_image_id (no source_image_reference, no custom_data)
#   - one network interface in azurerm_subnet.web, in the backend pool
#   - health_probe_id = the probe, upgrade_mode "Rolling" with a rolling_upgrade_policy
#   - depends_on the load balancer rule (Azure refuses a probe that no rule uses)
