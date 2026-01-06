variable "instance_name" {
  type        = string
  description = "RDS instance name"
}

variable "engine" {
  type        = string
  description = "Database engine type (MySQL, PostgreSQL, SQLServer, MariaDB)"
}

variable "engine_version" {
  type        = string
  description = "Database engine version"
}

variable "instance_type" {
  type        = string
  description = "Instance type (e.g., mysql.n2.medium.1)"
}

variable "storage_type" {
  type        = string
  description = "Storage type (cloud_essd, cloud_ssd)"
}

variable "instance_storage" {
  type        = number
  description = "Instance storage in GB"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where RDS will be deployed"
}

variable "vswitch_id" {
  type        = string
  description = "VSwitch ID for primary instance"
}

variable "zone_id" {
  type        = string
  description = "Primary zone ID"
}

variable "category" {
  type        = string
  description = "DB instance category (Basic, HighAvailability, AlwaysOn)"
}

variable "instance_charge_type" {
  type        = string
  description = "Instance charge type (Postpaid, Prepaid)"
  default     = "Postpaid"
}

variable "zone_id_slave_a" {
  type        = string
  description = "Secondary zone ID for high availability"
  default     = null
}

variable "maintain_time" {
  type        = string
  description = "Maintenance window (e.g., 03:00Z-04:00Z)"
  default     = "03:00Z-04:00Z"
}

variable "ip_whitelist" {
  type        = list(string)
  description = "IP whitelist for RDS access (CIDR format)"
  default     = []
}

variable "readonly_instance_count" {
  type        = number
  description = "Number of read-only instances to create"
  default     = 0
}

variable "ro_instance_type" {
  type        = string
  description = "Instance type for read-only instances (defaults to primary instance_type)"
  default     = null
}

variable "ro_instance_storage" {
  type        = number
  description = "Storage size for read-only instances (defaults to primary instance_storage)"
  default     = null
}

variable "ro_zone_ids" {
  type        = list(string)
  description = "Zone IDs for read-only instances (required if readonly_instance_count > 0)"
  default     = []
}

variable "ro_vswitch_ids" {
  type        = string
  description = "VSwitch IDs for read-only instances (defaults to primary vswitch_id)"
  default     = null
}

variable "enable_proxy" {
  type        = bool
  description = "Whether to enable RDS proxy for read/write splitting"
  default     = false
}

variable "proxy_vswitch_id" {
  type        = string
  description = "VSwitch ID for proxy (defaults to primary vswitch_id)"
  default     = null
}

variable "proxy_instance_num" {
  type        = number
  description = "Number of proxy instances"
  default     = 2
}

variable "proxy_connection_prefix" {
  type        = string
  description = "Proxy connection prefix"
  default     = ""
}

variable "proxy_port" {
  type        = number
  description = "Proxy port number"
}

variable "proxy_read_write_mode" {
  type        = string
  description = "Proxy read/write mode (ReadWrite, ReadOnly)"
  default     = "ReadWrite"
}

variable "proxy_max_delay_time" {
  type        = number
  description = "Maximum delay time in seconds for read-only instances"
  default     = 30
}

variable "proxy_features" {
  type        = string
  description = "Proxy features configuration"
  default     = "TransactionReadSqlRouteOptimizeStatus:1;ConnectionPersist:1;ReadWriteSpliting:1"
}

variable "proxy_distribution_type" {
  type        = string
  description = "Read-only instance distribution type (Standard, Custom)"
  default     = "Standard"
}

variable "proxy_primary_weight" {
  type        = number
  description = "Weight for primary instance in proxy (0-100)"
  default     = 100
}

variable "proxy_ro_weight" {
  type        = number
  description = "Weight for read-only instances in proxy (0-100)"
  default     = 100
}

variable "enable_public_connection" {
  type        = bool
  description = "Whether to enable public internet connection"
  default     = false
}

variable "public_connection_prefix" {
  type        = string
  description = "Public connection string prefix"
  default     = ""
}

variable "public_connection_port" {
  type        = string
  description = "Public connection port"
}
