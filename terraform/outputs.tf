output "victim_public_ip" {
  description = "Public IP of the vulnerable target VM — you'll attack this in Phase 5"
  value       = azurerm_public_ip.victim.ip_address
}

output "wazuh_public_ip" {
  description = "Public IP of the Wazuh SIEM VM — dashboard will be at https://<this-ip>"
  value       = azurerm_public_ip.wazuh.ip_address
}

output "storage_account_name" {
  description = "Storage account holding logs and the demo blob container"
  value       = azurerm_storage_account.main.name
}

output "demo_container_name" {
  description = "The blob container you'll intentionally misconfigure in Phase 5"
  value       = azurerm_storage_container.demo_data.name
}

output "log_analytics_workspace_name" {
  description = "Where your Activity Log and Flow Logs land — search here in Phase 2/6"
  value       = azurerm_log_analytics_workspace.main.name
}
