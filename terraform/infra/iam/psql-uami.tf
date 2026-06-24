resource "azurerm_user_assigned_identity" "psql" {
  name                = "uami-psql-dev"
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_federated_identity_credential" "psql" {
  name      = "fic-psql-dev"
  audience  = ["api://AzureADTokenExchange"]
  issuer    = var.aks_oidc_issuer_url
  parent_id = azurerm_user_assigned_identity.psql.id
  subject   = "system:serviceaccount:${var.psql_k8s_namespace}:${var.psql_k8s_sa_name}"
}

resource "azurerm_role_assignment" "psql_uami_reader" {
  scope                = var.psql_resource_id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.psql.principal_id
}

resource "null_resource" "psql_db_user" {
  count = var.enable_postgres_principal_bootstrap ? 1 : 0

  triggers = {
    uami_principal_id = azurerm_user_assigned_identity.psql.principal_id
    psql_db_name      = var.psql_db_name
  }

  provisioner "local-exec" {
    command = <<EOF
TOKEN=$(az account get-access-token --resource-type oss-rdbms --query accessToken -o tsv)
export PGPASSWORD=$TOKEN
psql "host=${var.psql_server_name}.postgres.database.azure.com port=5432 dbname=${var.psql_db_name} user=${var.psql_admin_user} sslmode=require" -c "
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = '${azurerm_user_assigned_identity.psql.name}') THEN
    PERFORM pgaadauth_create_principal('${azurerm_user_assigned_identity.psql.name}', false, false);
  END IF;
END
\$\$;
GRANT azure_pg_admin TO \"${azurerm_user_assigned_identity.psql.name}\";
"
EOF
  }

  depends_on = [azurerm_role_assignment.psql_uami_reader]
}
