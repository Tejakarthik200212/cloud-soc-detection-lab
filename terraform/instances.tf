# --- Public IP + Network Interface for the VICTIM VM ---
resource "azurerm_public_ip" "victim" {
  name                = "${var.project_name}-victim-ip"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "victim" {
  name                = "${var.project_name}-victim-nic"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.main.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.victim.id
  }
}

resource "azurerm_network_interface_security_group_association" "victim" {
  network_interface_id     = azurerm_network_interface.victim.id
  network_security_group_id = azurerm_network_security_group.victim.id
}

# --- The victim VM itself: this is what we attack in Phase 5 ---
# Standard_B1s = Free Tier eligible (1 vCPU, 1 GiB RAM), 750 hrs/month free
# for your first 12 months on Azure.
resource "azurerm_linux_virtual_machine" "victim" {
  name                = "${var.project_name}-victim"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  size                = "Standard_B2ats_v2"
  admin_username      = "azureuser"
  network_interface_ids = [azurerm_network_interface.victim.id]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(var.ssh_public_key_path)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 30
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = { Name = "${var.project_name}-victim" }
}

# --- Public IP + Network Interface for the WAZUH VM ---
resource "azurerm_public_ip" "wazuh" {
  name                = "${var.project_name}-wazuh-ip"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "wazuh" {
  name                = "${var.project_name}-wazuh-nic"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.main.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.wazuh.id
  }
}

resource "azurerm_network_interface_security_group_association" "wazuh" {
  network_interface_id     = azurerm_network_interface.wazuh.id
  network_security_group_id = azurerm_network_security_group.wazuh.id
}

# --- The Wazuh SIEM VM: this is where you collect + detect ---
# Also Standard_B1s to stay Free Tier eligible. Wazuh wants more RAM than
# 1 GiB, so the install script (Phase 3) adds swap space to compensate.
resource "azurerm_linux_virtual_machine" "wazuh" {
  name                = "${var.project_name}-wazuh-siem"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  size                = "Standard_B2s_v2"
  admin_username      = "azureuser"
  network_interface_ids = [azurerm_network_interface.wazuh.id]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(var.ssh_public_key_path)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 30
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = { Name = "${var.project_name}-wazuh-siem" }
}
