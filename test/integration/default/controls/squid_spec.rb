# frozen_string_literal: true

# wait for squid to be started
sleep 15

describe port(3128) do
  it { should be_listening }
end

describe directory('/var/spool/squid/00') do
  it { should exist }
end

describe command('squid -k parse -f /etc/squid/squid.conf') do
  its('exit_status') { should eq 0 }
end

describe file('/etc/squid/squid.conf') do
  its('content') { should include 'visible_hostname proxy.example.org' }
  its('content') { should include 'maximum_object_size_in_memory 256 KB' }
  its('content') { should include 'minimum_object_size 0 KB' }
  its('content') { should include 'cache_swap_low 80' }
  its('content') { should include 'cache_swap_high 92' }
  its('content') { should include 'refresh_pattern . 0 20% 4320' }
end
