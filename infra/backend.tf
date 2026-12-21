terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-proving-ground"
    storage_account_name = "sttfstatepgd0c8eb"
    container_name       = "tfstate"
    key                  = "proving-ground.tfstate"
    use_azuread_auth     = true
  }
}