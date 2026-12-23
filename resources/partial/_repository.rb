# frozen_string_literal: true

property :enable_repository_actions,
          [true, false],
          default: true

property :repository_uri, String
property :repository_key, String, default: 'https://artifacts.elastic.co/GPG-KEY-elasticsearch'
