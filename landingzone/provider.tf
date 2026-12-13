terraform {
  required_version = "~> 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }
}

provider "azurerm" {
  subscription_id = var.subscription_id
  features {
  }
}

# Provider for the network (hub) Subscription: used to read the hub resources and to create the hub-to-spoke peering.
provider "azurerm" {
  alias           = "network"
  subscription_id = var.network_subscription_id
  features {
  }
}
