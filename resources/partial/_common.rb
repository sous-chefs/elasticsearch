# frozen_string_literal: true

include ElasticsearchCookbook::Helpers
include ElasticsearchCookbook::VersionHelpers

property :instance_name,
          String

property :version,
        String,
        default: '8.19.12'

property :package_options,
        String

property :package_name, String, default: 'elasticsearch', regex: /\A[a-zA-Z0-9][a-zA-Z0-9._+-]*\z/
