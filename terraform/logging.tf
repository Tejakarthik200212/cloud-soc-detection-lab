data "azurerm_client_config" "current" {}

# --- Log Analytics Workspace: the central place logs get sent to and
#     searched from. This is Azure's closest equivalent to "a log lake." ---
resource "azurerm_log_analytics_workspace" "main" {
  name                = "${var.project_name}-logs"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

# --- Send the subscription's Activity Log (who did what) into the workspace ---
resource "azurerm_monitor_diagnostic_setting" "activity_log" {
  name                       = "${var.project_name}-activity-log"
  target_resource_id         = "/subscriptions/${var.subscription_id}"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "Administrative"
  }
  enabled_log {
    category = "Security"
  }
  enabled_log {
    category = "Policy"
  }
}

# --- Storage account: needed for NSG Flow Logs, and also hosts our
#     "misconfigured blob container" demo bucket ---
resource "azurerm_storage_account" "main" {
  name                     = "${replace(var.project_name, "-", "")}logs${substr(data.azurerm_client_config.current.subscription_id, 0, 8)}"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

# --- Network Watcher: required for NSG Flow Logs to work ---
resource "azurerm_network_watcher" "main" {
  name                = "${var.project_name}-netwatcher"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
}

# --- The "misconfigured storage" you'll intentionally break open in Phase 5.
#     Starts PRIVATE. You'll manually make it public during Phase 5, then
#     fix it again in Phase 8. Do not make it public here in Terraform. ---
resource "azurerm_storage_container" "demo_data" {
  name                  = "customer-data"
  storage_account_name  = azurerm_storage_account.main.name
  container_access_type = "private"
}

resource "azurerm_storage_blob" "dummy_file" {
  name                   = "sample-customer-export.csv"
  storage_account_name   = azurerm_storage_account.main.name
  storage_container_name = azurerm_storage_container.demo_data.name
  type                   = "Block"
  source_content         = "id,name,email\n1,Test User,test@example.com\n"
}

# --- Microsoft Defender for Cloud: the smart automatic threat alarm.
#     Using the Free tier keeps this at $0 — Standard tier (paid) adds
#     more advanced alerting, worth mentioning you know it exists. ---
resource "azurerm_security_center_subscription_pricing" "vms" {
  tier          = "Free"
  resource_type = "VirtualMachines"
}

resource "azurerm_security_center_subscription_pricing" "storage" {
  tier          = "Free"
  resource_type = "StorageAccounts"
}
