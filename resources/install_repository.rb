# frozen_string_literal: true

provides :elasticsearch_install_repository
unified_mode true

use 'partial/_common'
use 'partial/_repository'

include ElasticsearchCookbook::Helpers

action :install do
  major_version = new_resource.version.split('.').first

  es_user = find_es_resource(Chef.run_context, :elasticsearch_user, new_resource)

  unless es_user && es_user.username == 'elasticsearch' && es_user.groupname == 'elasticsearch'
    raise 'Custom usernames/group names is not supported in Elasticsearch 6+ repository installation'
  end

  if new_resource.enable_repository_actions
    if platform_family?('debian')
      apt_repository "elastic-#{major_version}.x" do
        uri(new_resource.repository_uri || "https://artifacts.elastic.co/packages/#{major_version}.x/apt")
        key new_resource.repository_key
        components ['main']
        distribution 'stable'
      end
    elsif platform_family?('suse')
      zypper_repository "elastic-#{major_version}.x" do
        baseurl(new_resource.repository_uri || "https://artifacts.elastic.co/packages/#{major_version}.x/yum")
        gpgkey new_resource.repository_key
        type 'rpm-md'
        gpgcheck true
        action :create
      end
    else
      yum_repository "elastic-#{major_version}.x" do
        baseurl(new_resource.repository_uri || "https://artifacts.elastic.co/packages/#{major_version}.x/yum")
        gpgkey new_resource.repository_key
        action :create
      end
    end
  end

  package new_resource.package_name do
    options new_resource.package_options
    version new_resource.version
    action :install
  end
end

action :remove do
  major_version = new_resource.version.split('.').first

  if new_resource.enable_repository_actions
    if platform_family?('debian')
      apt_repository "elastic-#{major_version}.x" do
        action :remove
      end
    elsif platform_family?('suse')
      zypper_repository "elastic-#{major_version}.x" do
        action :remove
      end
    else
      yum_repository "elastic-#{major_version}.x" do
        action :remove
      end
    end
  end

  package new_resource.package_name do
    options new_resource.package_options
    version new_resource.version
    action :remove
  end
end

action_class do
  include ElasticsearchCookbook::Helpers
end
