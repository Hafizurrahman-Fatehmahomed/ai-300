# Terraform variables for exact workload
# Customer: cc1
# Environment: Production

resource_group_name   = "cc1-rg-exact-p-weu-01"
vnet_address_space    = "10.10.0.0/24"
subnet_address_prefix = "10.10.0.0/24"
vm_size               = "Standard_D2s_v3"
admin_username        = "azureadmin"
admin_password        = "CHANGE_ME_SECURE_PASSWORD" # Use Key Vault or environment variable
data_disk_size_gb     = 128
environment           = "Production"
workload_name         = "exact"
cost_center           = "TO_BE_DEFINED"
owner                 = "AppsTeam"
criticality           = "Medium"
