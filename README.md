# tfmodule-alicloud-rds-ha

Terraform module for deploying Alibaba Cloud RDS instances with High Availability configuration, including support for read-only replicas, database proxy, and IP whitelisting.

## Features

- **High Availability**: Deploy RDS instances with multi-zone disaster recovery support
- **Read-Only Replicas**: Create multiple read-only instances across different zones for read scalability
- **Database Proxy**: Enable RDS proxy for read/write splitting with customizable load balancing
- **IP Whitelisting**: Manage IP whitelist templates for secure database access
- **Public Connection**: Optional public internet connectivity with custom connection prefix
- **Multiple Database Engines**: Support for MySQL, PostgreSQL, SQL Server, and MariaDB
- **Flexible Storage**: Support for cloud_essd and cloud_ssd storage types
- **Maintenance Window**: Configure custom maintenance windows for updates

## Usage

### Basic Example

```hcl
module "rds_ha" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-rds-ha"

  instance_name   = "my-rds-instance"
  engine          = "MySQL"
  engine_version  = "8.0"
  instance_type   = "mysql.n2.medium.1"
  storage_type    = "cloud_essd"
  instance_storage = 50
  category        = "HighAvailability"

  vpc_id          = "vpc-xxxxx"
  vswitch_id      = "vsw-xxxxx"
  zone_id         = "ap-southeast-5a"
  zone_id_slave_a = "ap-southeast-5b"

  ip_whitelist = [
    "10.0.0.0/8",
    "172.16.0.0/12"
  ]
}
```

### High Availability with Read-Only Replicas

```hcl
module "rds_ha_with_ro" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-rds-ha"

  instance_name   = "production-db"
  engine          = "MySQL"
  engine_version  = "8.0"
  instance_type   = "mysql.n4.large.1"
  storage_type    = "cloud_essd"
  instance_storage = 100
  category        = "HighAvailability"

  vpc_id          = "vpc-xxxxx"
  vswitch_id      = "vsw-primary"
  zone_id         = "ap-southeast-5a"
  zone_id_slave_a = "ap-southeast-5b"

  # Read-only replicas
  readonly_instance_count = 2
  ro_instance_type        = "mysql.n2.medium.1"
  ro_instance_storage     = 100
  ro_zone_ids            = ["ap-southeast-5a", "ap-southeast-5b"]
  ro_vswitch_ids         = "vsw-readonly"

  # Maintenance window
  maintain_time = "03:00Z-04:00Z"

  ip_whitelist = ["10.0.0.0/16"]
}
```

### Complete Setup with Database Proxy and Public Access

```hcl
module "rds_complete" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-rds-ha"

  instance_name   = "app-database"
  engine          = "PostgreSQL"
  engine_version  = "13.0"
  instance_type   = "pg.n4.xlarge.1"
  storage_type    = "cloud_essd"
  instance_storage = 200
  category        = "HighAvailability"

  vpc_id          = "vpc-xxxxx"
  vswitch_id      = "vsw-primary"
  zone_id         = "ap-southeast-5a"
  zone_id_slave_a = "ap-southeast-5c"

  # Read-only instances
  readonly_instance_count = 3
  ro_zone_ids            = ["ap-southeast-5a", "ap-southeast-5b", "ap-southeast-5c"]

  # Database proxy for read/write splitting
  enable_proxy              = true
  proxy_instance_num        = 2
  proxy_connection_prefix   = "app-db-proxy"
  proxy_port               = 3306
  proxy_read_write_mode    = "ReadWrite"
  proxy_max_delay_time     = 30
  proxy_distribution_type  = "Standard"
  proxy_primary_weight     = 100
  proxy_ro_weight          = 100

  # Public connection
  enable_public_connection  = true
  public_connection_prefix  = "app-db-public"
  public_connection_port    = "3306"

  # Security
  ip_whitelist = [
    "10.0.0.0/8",
    "192.168.1.0/24"
  ]

  # Charge type
  instance_charge_type = "Postpaid"
  maintain_time       = "02:00Z-03:00Z"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| instance_name | RDS instance name | `string` | n/a | yes |
| engine | Database engine type (MySQL, PostgreSQL, SQLServer, MariaDB) | `string` | n/a | yes |
| engine_version | Database engine version | `string` | n/a | yes |
| instance_type | Instance type (e.g., mysql.n2.medium.1) | `string` | n/a | yes |
| storage_type | Storage type (cloud_essd, cloud_ssd) | `string` | n/a | yes |
| instance_storage | Instance storage in GB | `number` | n/a | yes |
| vpc_id | VPC ID where RDS will be deployed | `string` | n/a | yes |
| vswitch_id | VSwitch ID for primary instance | `string` | n/a | yes |
| zone_id | Primary zone ID | `string` | n/a | yes |
| category | DB instance category (Basic, HighAvailability, AlwaysOn) | `string` | n/a | yes |
| instance_charge_type | Instance charge type (Postpaid, Prepaid) | `string` | `"Postpaid"` | no |
| zone_id_slave_a | Secondary zone ID for high availability | `string` | `null` | no |
| maintain_time | Maintenance window (e.g., 03:00Z-04:00Z) | `string` | `"03:00Z-04:00Z"` | no |
| ip_whitelist | IP whitelist for RDS access (CIDR format) | `list(string)` | `[]` | no |
| readonly_instance_count | Number of read-only instances to create | `number` | `0` | no |
| ro_instance_type | Instance type for read-only instances (defaults to primary instance_type) | `string` | `null` | no |
| ro_instance_storage | Storage size for read-only instances (defaults to primary instance_storage) | `number` | `null` | no |
| ro_zone_ids | Zone IDs for read-only instances (required if readonly_instance_count > 0) | `list(string)` | `[]` | no |
| ro_vswitch_ids | VSwitch IDs for read-only instances (defaults to primary vswitch_id) | `string` | `null` | no |
| enable_proxy | Whether to enable RDS proxy for read/write splitting | `bool` | `false` | no |
| proxy_vswitch_id | VSwitch ID for proxy (defaults to primary vswitch_id) | `string` | `null` | no |
| proxy_instance_num | Number of proxy instances | `number` | `2` | no |
| proxy_connection_prefix | Proxy connection prefix | `string` | `""` | no |
| proxy_port | Proxy port number | `number` | n/a | no* |
| proxy_read_write_mode | Proxy read/write mode (ReadWrite, ReadOnly) | `string` | `"ReadWrite"` | no |
| proxy_max_delay_time | Maximum delay time in seconds for read-only instances | `number` | `30` | no |
| proxy_features | Proxy features configuration | `string` | `"TransactionReadSqlRouteOptimizeStatus:1;ConnectionPersist:1;ReadWriteSpliting:1"` | no |
| proxy_distribution_type | Read-only instance distribution type (Standard, Custom) | `string` | `"Standard"` | no |
| proxy_primary_weight | Weight for primary instance in proxy (0-100) | `number` | `100` | no |
| proxy_ro_weight | Weight for read-only instances in proxy (0-100) | `number` | `100` | no |
| enable_public_connection | Whether to enable public internet connection | `bool` | `false` | no |
| public_connection_prefix | Public connection string prefix | `string` | `""` | no |
| public_connection_port | Public connection port | `string` | n/a | no* |

*Required when the corresponding feature is enabled

## Outputs

| Name | Description |
|------|-------------|
| instance_id | The ID of the primary RDS instance |
| connection_string | The connection string of the primary RDS instance |
| port | The port of the primary RDS instance |
| ro_instance_ids | List of read-only instance IDs |
| ro_connection_strings | List of read-only instance connection strings |
| proxy_connection_string | The connection string of the database proxy (null if proxy is disabled) |
| public_connection_string | The public connection string (null if public connection is disabled) |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| alicloud | >= 1.260.1, < 2.0.0 |

## Notes

- For HighAvailability category, it is recommended to specify `zone_id_slave_a` for multi-zone deployment
- When creating read-only instances, ensure `ro_zone_ids` contains enough zones for the `readonly_instance_count`
- Database proxy requires at least one read-only instance to be effective for read/write splitting
- Public connection exposes your database to the internet; use IP whitelist to restrict access
- The maintenance window format follows UTC timezone (e.g., "03:00Z-04:00Z")

## Changelog

See [CHANGELOG.md](./CHANGELOG.md) for version history and changes.