output "resource_group_name" {
  description = "Name of the Azure resource group."
  value       = azurerm_resource_group.main.name
}

output "container_registry_login_server" {
  description = "Login server URL for the Azure Container Registry."
  value       = azurerm_container_registry.main.login_server
}

output "container_app_url" {
  description = "Public FQDN for the Azure Container App."
  value       = "https://${azurerm_container_app.main.ingress[0].fqdn}"
}
