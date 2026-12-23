# frozen_string_literal: true

require 'spec_helper'

describe 'Squid instance configuration' do
  step_into :squid
  platform 'ubuntu', '24.04'
  let(:path) { '/srv/proxy/squid.conf' }

  context 'with an alternate package, cache policy and listeners' do
    recipe do
      squid 'edge' do
        package_name 'squid-custom'
        package_version '5.9'
        binary_path '/opt/squid/sbin/squid'
        config_file '/srv/proxy/squid.conf'
        detected_version 5.9
        use_data_bags false
        visible_hostname 'edge.example.org'
        hosts_file '/srv/proxy/hosts'
        max_mem_obj_size_kb 256
        min_obj_size_kb 0
        cache_swap_low 75
        cache_swap_high 90
        cache_peer ['cache_peer first parent 3128 0', 'cache_peer second parent 3128 0']
        refresh_patterns ['-i .zip$ 60 10% 1440', '. 0 20% 4320']
        access_logs ['stdio:/tmp/local.log squid localnet', 'stdio:/tmp/all.log squid']
        acls [%w(allow staff business_hours trusted)]
        host_acls [%w(staff src 192.0.2.1 192.0.2.2)]
        port [3128, 3130]
      end
    end

    it 'selects the package version and invokes the correct binary and configuration' do
      is_expected.to install_package('squid-custom').with(version: '5.9')
      is_expected.to run_execute('initialize squid cache dir').with(command: ['/opt/squid/sbin/squid', '-Nz', '-f', path])
    end

    it 'renders named settings and cache thresholds' do
      ['visible_hostname edge.example.org', 'hosts_file /srv/proxy/hosts', 'maximum_object_size_in_memory 256 KB',
       'minimum_object_size 0 KB', 'cache_swap_low 75', 'cache_swap_high 90'].each do |line|
        is_expected.to render_file(path).with_content(line)
      end
    end

    it 'keeps repeated directives in order and replaces default refresh and log lines' do
      is_expected.to render_file(path).with_content(/cache_peer first parent 3128 0\s+cache_peer second parent 3128 0/)
      is_expected.to render_file(path).with_content(/refresh_pattern -i .zip\$ 60 10% 1440\s+refresh_pattern . 0 20% 4320/)
      is_expected.to render_file(path).with_content(%r{access_log stdio:/tmp/local.log squid localnet\s+access_log stdio:/tmp/all.log squid})
      is_expected.not_to render_file(path).with_content(%r{\^ftp:|/var/log/squid/access.log})
    end

    it 'retains every operand of inline rules without fetching external bags' do
      is_expected.to render_file(path).with_content('acl staff src 192.0.2.1 192.0.2.2')
      is_expected.to render_file(path).with_content('http_access allow staff business_hours trusted')
    end
  end

  context 'with a separate executable' do
    recipe do
      squid 'edge' do
        binary_path '/usr/local/bin/squid'
        use_data_bags false
      end
    end

    it 'detects the version from the selected program and leaves external ACLs alone' do
      stubs_for_provider('squid[edge]') do |provider|
        expect(provider).to receive(:shell_out).with('/usr/local/bin/squid', '-v')
                                               .and_return(double(stdout: '', stderr: 'Squid Cache: Version 10.1'))
        expect(provider).not_to receive(:squid_load_acls)
      end
      expect(chef_run.template('/etc/squid/squid.conf').variables[:version]).to eq(10.1)
    end
  end

  context 'with inverted cache thresholds' do
    recipe do
      squid 'proxy' do
        cache_swap_low 90
        cache_swap_high 80
      end
    end
    it { expect { chef_run }.to raise_error(ArgumentError, /cache_swap_low/) }
  end

  context 'when removing a shared directory' do
    before do
      allow(Dir).to receive(:exist?).and_call_original
      allow(Dir).to receive(:exist?).with('/etc/squid/conf.d').and_return(true)
      allow(Dir).to receive(:empty?).and_call_original
      allow(Dir).to receive(:empty?).with('/etc/squid/conf.d').and_return(false)
    end

    recipe do
      squid 'proxy' do
        config_include_dir '/etc/squid/conf.d'
        action :remove
      end
    end

    it { is_expected.not_to delete_directory('/etc/squid/conf.d') }
  end
end
