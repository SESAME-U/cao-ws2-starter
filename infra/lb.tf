# TODO Part C: the load balancer, Standard SKU everywhere.
#
#   azurerm_public_ip.lb                      Static, Standard
#   azurerm_lb.web                            one frontend_ip_configuration named "public"
#   azurerm_lb_backend_address_pool.web       the scale set joins it
#   azurerm_lb_probe.http                     Http on port 80, request_path "/", every 5 seconds
#   azurerm_lb_rule.http                      Tcp 80 -> 80, through the probe and the pool
