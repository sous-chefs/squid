# frozen_string_literal: true

apt_update

# Enforce SELinux
if platform_family?('rhel', 'amazon', 'fedora')
  execute 'setenforce 1' do
    only_if '[[ $(getenforce) == "Enforcing" ]]'
  end
end

squid 'default' do
  visible_hostname 'proxy.example.org'
  cache_swap_low 80
  cache_swap_high 92
  min_obj_size_kb 0
  max_mem_obj_size_kb 256
  refresh_patterns ['. 0 20% 4320']
  use_data_bags false
  cache_size 10
  cache_mem 10
end
