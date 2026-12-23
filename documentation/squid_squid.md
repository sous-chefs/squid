# squid

Installs and configures Squid as a caching proxy.

## Actions

* `:install` - Installs the package, creates configuration directories, renders configuration,
  initializes cache directories when enabled, and enables and starts the service.
* `:remove` - Stops and disables the service, removes cookbook-managed configuration artifacts,
  and removes the package.

## Properties

* `package_name` - Package to install. Default: `squid`.
* `package_version` - Optional package version.
* `binary_path` - Executable for version detection and cache initialisation.
  Defaults to the package name. Cache initialisation uses `config_file`.
* `service_name` - Service to manage. Default: `squid`.
* `config_dir` - Squid configuration directory. Defaults to `/etc/squid`, or
  `/usr/local/etc/squid` on FreeBSD.
* `config_include_dir` - Optional include directory for additional `.conf` files.
  Existing placeholder contents are preserved. Removal cleans up the
  cookbook placeholder and removes the directory only when empty.
* `config_file` - Main Squid configuration file. Default: `<config_dir>/squid.conf`.
* `log_dir` - Squid log directory. Default: `/var/log/squid`.
* `cache_dir` - Squid cache directory. Defaults to `/var/spool/squid`, or `/var/squid/cache` on
  FreeBSD.
* `coredump_dir` - Squid coredump directory. Default: `cache_dir`.
* `port` - HTTP port or ports. Default: `3128`.
* `timeout`, `opts`, `max_file_descriptors` - RHEL sysconfig settings.
* `directives` - Additional lines appended to `squid.conf`.
* `acls_databag_name`, `hosts_databag_name`, `urls_databag_name` - Data bags used for ACL input.
* `host_acls`, `url_acls`, `acls` - Inline ACL arrays added to data bag ACLs.
  The template preserves every operand in each rule.
* `use_data_bags` - Set to false to use only inline rules.
* `visible_hostname` - Optional proxy hostname.
* `hosts_file` - Hosts file path, default `/etc/hosts`.
* `acl_element` - Default ACL element for URL data bag entries. Default: `url_regex`.
* `localnets`, `ssl_ports`, `safe_ports` - Built-in ACL values.
* `enable_safe_ports_restriction`, `enable_connect_restriction`, `http_access_deny_all`,
  `icp_access_deny_all` - Access-control toggles.
* `cache_mem`, `cache_size`, `max_obj_size`, `max_obj_size_unit`, `enable_cache_dir` - Cache
  configuration.
* `logformats`, `access_log_option`, `log_module` - Logging configuration.
* `cache_peer` - One or more complete `cache_peer` lines in order.
* `min_obj_size_kb` - Minimum size of a cached object in KB.
* `max_mem_obj_size_kb` - Maximum object size in the memory cache in KB.
* `cache_swap_low`, `cache_swap_high` - Disk cache watermarks as integer
  percentages. The low value must be below the high value. Validation
  uses 90 and 95 respectively for omitted values.
* `refresh_patterns` - Ordered array replacing the default refresh rules.
  Omit the `refresh_pattern` prefix. An empty list suppresses the rules.
* `access_logs` - Nonempty array of log destinations with optional format
  and ACLs, replacing the single default access log. Omit the `access_log` prefix.
* `detected_version` - Optional Squid version override for rendered version-specific directives.
  Defaults to runtime detection with `<binary_path> -v`.
* `enable_ldap`, `ldap_host`, `ldap_basedn`, `ldap_binddn`, `ldap_bindpassword`,
  `ldap_searchfilter`, `ldap_version`, `ldap_program`, `ldap_authchildren`, `ldap_authrealm`,
  `ldap_authcredentialsttl` - LDAP authentication configuration.

## Examples

```ruby
squid 'default' do
  cache_size 10
  cache_mem 10
  visible_hostname 'proxy.example.org'
  max_mem_obj_size_kb 256
  refresh_patterns ['. 0 20% 4320']
  access_logs ['stdio:/var/log/squid/access.log squid']
end
```

```ruby
squid 'default' do
  config_include_dir '/etc/squid/conf.d'
  http_access_deny_all false
  icp_access_deny_all false
end
```
