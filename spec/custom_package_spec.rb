# frozen_string_literal: true

require_relative 'spec_helper'

describe 'Elasticsearch package selection' do
  step_into :elasticsearch_install, :elasticsearch_install_package, :elasticsearch_install_repository, :elasticsearch_user
  platform 'ubuntu', '22.04'

  context 'with a private repository' do
    recipe do
      elasticsearch_user 'elasticsearch'
      elasticsearch_install 'elasticsearch' do
        version '7.10.2'
        package_name 'elasticsearch-oss'
        repository_uri 'https://packages.example.org/oss'
        repository_key 'https://packages.example.org/signing-key'
      end
    end

    it { is_expected.to install_package('elasticsearch-oss').with(version: '7.10.2') }
    it { is_expected.to add_apt_repository('elastic-7.x').with(uri: 'https://packages.example.org/oss', key: ['https://packages.example.org/signing-key']) }
  end

  context 'with an RPM mirror' do
    platform 'almalinux', '9'

    recipe do
      elasticsearch_user 'elasticsearch'
      elasticsearch_install 'elasticsearch' do
        repository_uri 'https://packages.example.org/yum'
        repository_key 'https://packages.example.org/rpm.key'
      end
    end

    it 'uses the configured base URL and signing key' do
      repository = chef_run.yum_repository('elastic-8.x')
      expect(Array(repository.baseurl)).to eq(['https://packages.example.org/yum'])
      expect(Array(repository.gpgkey)).to eq(['https://packages.example.org/rpm.key'])
    end
  end

  context 'with an incomplete package URL' do
    recipe do
      elasticsearch_install 'elasticsearch' do
        type 'package'
        download_url 'https://packages.example.org/releases/'
      end
    end

    it { expect { chef_run }.to raise_error(ArgumentError, /package filename/) }
  end

  context 'when the package source is externally managed' do
    recipe do
      elasticsearch_install 'elasticsearch' do
        enable_repository_actions false
        action :remove
      end
    end

    it { is_expected.to remove_package('elasticsearch') }
    it { is_expected.not_to remove_apt_repository('elastic-8.x') }
  end

  context 'when removing an older major release' do
    recipe do
      elasticsearch_install 'elasticsearch' do
        version '7.10.2'
        package_name 'elasticsearch-oss'
        action :remove
      end
    end

    it { is_expected.to remove_apt_repository('elastic-7.x') }
    it { is_expected.to remove_package('elasticsearch-oss') }
  end

  context 'with a direct package URL' do
    recipe do
      elasticsearch_install 'elasticsearch' do
        type 'package'
        download_url 'https://packages.example.org/oss.deb?channel=stable'
        download_checksum 'a' * 64
        package_name 'elasticsearch-oss'
        package_options '--force-confold'
      end
    end

    it { is_expected.to create_remote_file("#{Chef::Config[:file_cache_path]}/oss.deb").with(checksum: 'a' * 64) }
    it { is_expected.to install_dpkg_package('oss.deb').with(package_name: 'elasticsearch-oss', options: ['--force-confold']) }
  end

  context 'when removing a downloaded package' do
    recipe do
      elasticsearch_install 'elasticsearch' do
        type 'package'
        package_name 'elasticsearch-oss'
        action :remove
      end
    end

    it { is_expected.to remove_package('elasticsearch-oss') }
  end
end
