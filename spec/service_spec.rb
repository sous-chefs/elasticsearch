# frozen_string_literal: true

require_relative 'spec_helper'

describe 'elasticsearch_service' do
  step_into :elasticsearch_service, :elasticsearch_user
  platform 'ubuntu', '22.04'

  context 'with restart policy' do
    recipe do
      elasticsearch_user 'elasticsearch'
      elasticsearch_install 'elasticsearch' do
        type 'package'
      end
      elasticsearch_configure 'elasticsearch' do
        allocated_memory '256m'
      end
      elasticsearch_service 'elasticsearch' do
        restart_policy 'on-failure'
        restart_sec 30
      end
    end

    it 'creates systemd unit with restart policy' do
      expect(chef_run).to create_systemd_unit('elasticsearch').with(
        content: hash_including(
          Service: hash_including(
            Restart: 'on-failure',
            RestartSec: 30
          )
        )
      )
    end

    it { is_expected.to enable_service('elasticsearch') }
    it { is_expected.to start_service('elasticsearch') }
  end

  context 'with a custom home and a persistent PID path' do
    recipe do
      elasticsearch_user 'elasticsearch'
      elasticsearch_configure 'elasticsearch' do
        path_home '/opt/elastic'
        path_pid '/srv/elastic/pid'
      end
      elasticsearch_service 'elasticsearch'
    end

    it 'resolves the binary under the configured home and leaves the PID path to Chef' do
      unit = chef_run.systemd_unit('elasticsearch').content[:Service]
      expect(unit).not_to have_key(:RuntimeDirectory)
      expect(unit[:ExecStart]).to start_with('/opt/elastic/bin/systemd-entrypoint ')
    end
  end

  context 'with default configuration' do
    recipe do
      elasticsearch_user 'elasticsearch'
      elasticsearch_install 'elasticsearch' do
        type 'package'
      end
      elasticsearch_configure 'elasticsearch' do
        allocated_memory '256m'
      end
      elasticsearch_service 'elasticsearch'
    end

    it 'creates systemd unit without restart policy' do
      systemd_unit = chef_run.systemd_unit('elasticsearch')
      expect(systemd_unit.content[:Service]).not_to have_key(:Restart)
      expect(systemd_unit.content[:Service]).not_to have_key(:RestartSec)
    end
  end
end

describe 'Elasticsearch instance paths and limits' do
  step_into :elasticsearch_service
  platform 'ubuntu', '22.04'

  recipe do
    elasticsearch_user 'search'
    elasticsearch_configure 'search' do
      path_pid '/run/search'
      path_conf '/srv/search/config'
      path_bin '/opt/search/bin'
      nofile_limit '70000'
    end
    elasticsearch_service 'search' do
      process_limit 8192
      start_timeout 600
      stop_timeout 0
    end
  end

  let(:unit) { chef_run.systemd_unit('search').content[:Service] }

  it 'uses the instance paths' do
    expect(unit[:Environment]).to include('ES_PATH_CONF=/srv/search/config', 'PID_DIR=/run/search')
    expect(unit[:ExecStart]).to start_with('/opt/search/bin/systemd-entrypoint ')
    expect(unit[:RuntimeDirectory]).to eq('search')
  end

  it 'applies limits and timeouts including zero' do
    expect(unit).to include(LimitNOFILE: '70000', LimitNPROC: '8192', TimeoutStartSec: '600', TimeoutStopSec: '0')
  end
end
