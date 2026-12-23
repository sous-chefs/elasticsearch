# frozen_string_literal: true

provides :elasticsearch_install
unified_mode true

use 'partial/_common'
use 'partial/_package'
use 'partial/_repository'

property :type,
        String,
        equal_to: %w(package tarball repository),
        default: 'repository'

action :install do
  case new_resource.type
  when 'tarball'
    raise 'Tarball method is not currently supported, due to no supporting systemd service'
  when 'package'
    elasticsearch_install_package "ElasticSearch #{new_resource.version}" do
      version new_resource.version
      instance_name new_resource.instance_name
      package_options new_resource.package_options
      package_name new_resource.package_name
      download_url new_resource.download_url
      download_checksum new_resource.download_checksum
    end
  when 'repository'
    elasticsearch_install_repository "ElasticSearch #{new_resource.version}" do
      version new_resource.version
      instance_name new_resource.instance_name
      enable_repository_actions new_resource.enable_repository_actions
      repository_uri new_resource.repository_uri
      repository_key new_resource.repository_key
      package_name new_resource.package_name
      package_options new_resource.package_options
    end
  else
    raise "#{new_resource.type} is not a valid install type"
  end
end

action :remove do
  case new_resource.type
  when 'package'
    elasticsearch_install_package "ElasticSearch #{new_resource.version}" do
      version new_resource.version
      package_options new_resource.package_options
      package_name new_resource.package_name
      action :remove
    end
  when 'repository'
    elasticsearch_install_repository "ElasticSearch #{new_resource.version}" do
      enable_repository_actions new_resource.enable_repository_actions
      version new_resource.version
      package_options new_resource.package_options
      package_name new_resource.package_name
      action :remove
    end
  else
    raise "#{new_resource.type} is not a valid install type"
  end
end
