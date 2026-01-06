output "instance_id" {
  value = alicloud_db_instance.rds.id
}

output "connection_string" {
  value = alicloud_db_instance.rds.connection_string
}

output "port" {
  value = alicloud_db_instance.rds.port
}

output "ro_instance_ids" {
  value = [for ro in alicloud_db_readonly_instance.ro : ro.id]
}

output "ro_connection_strings" {
  value = [for ro in alicloud_db_readonly_instance.ro : ro.connection_string]
}

output "proxy_connection_string" {
  value = var.enable_proxy ? alicloud_rds_db_proxy.proxy[0].db_proxy_connection_string : null
}

output "public_connection_string" {
  value = var.enable_public_connection ? alicloud_db_connection.public[0].connection_string : null
}