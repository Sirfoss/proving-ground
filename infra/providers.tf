terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"   # check registry.terraform.io for the current major version
    }
  }
}

provider "azurerm" {
  features {}
  storage_use_azuread = true
}