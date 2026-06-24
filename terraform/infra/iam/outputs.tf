output "psql_uami_client_id" {
  value = azurerm_user_assigned_identity.psql.client_id
}

output "psql_uami_principal_id" {
  value = azurerm_user_assigned_identity.psql.principal_id
}

output "psql_db_username" {
  value = azurerm_user_assigned_identity.psql.name
}
