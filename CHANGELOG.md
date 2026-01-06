# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-01-06

### Added

- Initial release of Alibaba Cloud RDS High Availability Terraform module
- Support for creating RDS instances with HighAvailability category
- Multi-zone deployment support with configurable primary and secondary zones
- Read-only replica creation with customizable count and specifications
- IP whitelist template management for secure database access
- Database proxy support for read/write splitting with the following features:
  - Configurable number of proxy instances
  - Custom connection prefix and port
  - Adjustable read/write mode (ReadWrite, ReadOnly)
  - Load balancing with weight configuration for primary and read-only instances
  - Maximum delay time configuration for read-only instances
  - Support for Standard and Custom distribution types
- Public internet connection option with custom connection prefix and port
- Support for multiple database engines:
  - MySQL
  - PostgreSQL
  - SQL Server
  - MariaDB
- Flexible storage options (cloud_essd, cloud_ssd)
- Configurable maintenance window
- Support for both Postpaid and Prepaid billing
- Comprehensive output variables including:
  - Primary instance ID and connection string
  - Read-only instance IDs and connection strings
  - Database proxy connection string
  - Public connection string