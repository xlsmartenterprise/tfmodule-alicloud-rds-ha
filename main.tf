# IP Whitelist Template
resource "alicloud_rds_whitelist_template" "whitelist" {
  count         = length(var.ip_whitelist) > 0 ? 1 : 0
  ip_white_list = join(",", var.ip_whitelist)
  template_name = "${var.instance_name}-whitelist"
}

# RDS Primary Instance
resource "alicloud_db_instance" "rds" {
  instance_name            = var.instance_name
  engine                   = var.engine
  engine_version           = var.engine_version
  instance_type            = var.instance_type
  category                 = var.category
  db_instance_storage_type = var.storage_type
  instance_storage         = var.instance_storage
  instance_charge_type     = var.instance_charge_type

  # Network configuration
  vswitch_id      = var.vswitch_id
  zone_id         = var.zone_id
  zone_id_slave_a = var.zone_id_slave_a

  # Security configuration
  template_id_list = length(var.ip_whitelist) > 0 ? [alicloud_rds_whitelist_template.whitelist[0].id] : []

  # Maintenance window
  maintain_time = var.maintain_time

}

# Read-Only Instances
resource "alicloud_db_readonly_instance" "ro" {
  count                 = var.readonly_instance_count
  master_db_instance_id = alicloud_db_instance.rds.id
  engine_version        = var.engine_version
  instance_storage      = var.ro_instance_storage != null ? var.ro_instance_storage : var.instance_storage
  instance_type         = var.ro_instance_type != null ? var.ro_instance_type : var.instance_type
  instance_name         = "${var.instance_name}-ro-${count.index + 1}"
  zone_id               = var.ro_zone_ids[count.index % length(var.ro_zone_ids)]
  vswitch_id            = var.ro_vswitch_ids != null ? var.ro_vswitch_ids : var.vswitch_id
}

# RDS DB Proxy
resource "alicloud_rds_db_proxy" "proxy" {
  count                 = var.enable_proxy ? 1 : 0
  instance_id           = alicloud_db_instance.rds.id
  instance_network_type = "VPC"
  vpc_id                = var.vpc_id
  vswitch_id            = var.proxy_vswitch_id != null ? var.proxy_vswitch_id : var.vswitch_id

  db_proxy_instance_num                = var.proxy_instance_num
  db_proxy_connection_prefix           = var.proxy_connection_prefix
  db_proxy_connect_string_port         = var.proxy_port
  db_proxy_endpoint_read_write_mode    = var.proxy_read_write_mode
  read_only_instance_max_delay_time    = var.proxy_max_delay_time
  db_proxy_features                    = var.proxy_features
  read_only_instance_distribution_type = var.proxy_distribution_type

  # Weight configuration for primary
  read_only_instance_weight {
    instance_id = alicloud_db_instance.rds.id
    weight      = var.proxy_primary_weight
  }

  # Weight configuration for read-only instances
  dynamic "read_only_instance_weight" {
    for_each = alicloud_db_readonly_instance.ro
    content {
      instance_id = read_only_instance_weight.value.id
      weight      = var.proxy_ro_weight
    }
  }

  depends_on = [
    alicloud_db_instance.rds,
    alicloud_db_readonly_instance.ro
  ]
}

# Public connection
resource "alicloud_db_connection" "public" {
  count             = var.enable_public_connection ? 1 : 0
  instance_id       = alicloud_db_instance.rds.id
  connection_prefix = var.public_connection_prefix
  port              = var.public_connection_port
}
