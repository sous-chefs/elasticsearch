# frozen_string_literal: true

require 'uri'

provides :elasticsearch_install_package
unified_mode true

include ElasticsearchCookbook::Helpers

use 'partial/_common'
use 'partial/_package'

action :install do
  remote_file package_filename do
    source new_resource.download_url
    checksum new_resource.download_checksum
    mode '0644'
    action :create
  end

  if platform_family?('debian')
    dpkg_package filename_from_url do
      package_name new_resource.package_name
      options new_resource.package_options
      source package_filename
      action :install
    end
  elsif platform_family?('suse')
    execute 'import elasticsearch GPG key' do
      command 'rpm --import https://artifacts.elastic.co/GPG-KEY-elasticsearch'
      not_if 'rpm -q gpg-pubkey --qf "%{summary}\n" | grep -q Elasticsearch'
    end

    package filename_from_url do
      package_name new_resource.package_name
      options new_resource.package_options
      source package_filename
      action :install
    end
  else
    package filename_from_url do
      package_name new_resource.package_name
      options new_resource.package_options
      source package_filename
      action :install
    end
  end
end

action :remove do
  package new_resource.package_name do
    options new_resource.package_options
    action :remove
  end
end

action_class do
  include ElasticsearchCookbook::Helpers

  def package_filename
    "#{Chef::Config[:file_cache_path]}/#{filename_from_url}"
  end

  def filename_from_url
    name = ::URI.parse(new_resource.download_url).path.to_s.split('/', -1).last
    raise ArgumentError, 'download_url must end with a package filename' if name.to_s.empty? || %w(. ..).include?(name)

    name
  end
end
