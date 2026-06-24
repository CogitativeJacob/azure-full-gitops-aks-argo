output "resource_id" {
  value = module.psql-avm.resource_id
}

output "fqdn" {
  value = module.psql-avm.fqdn
}

output "name" {
  value = module.psql-avm.name
}

output "db_name" {
  value = module.psql-avm.database_name["pgdb"].name
}
