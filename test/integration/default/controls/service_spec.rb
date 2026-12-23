control 'Service' do
  describe service('elasticsearch') do
    it { should be_installed }
    it { should be_enabled }
    it { should be_running }
  end
end

control 'Elasticsearch systemd limits' do
  describe file('/etc/systemd/system/elasticsearch.service') do
    its('content') { should include 'RuntimeDirectory=elasticsearch' }
    its('content') { should include 'LimitNPROC=8192' }
    its('content') { should include 'LimitNOFILE=70000' }
    its('content') { should include 'TimeoutStartSec=1000' }
    its('content') { should include 'TimeoutStopSec=300' }
    its('content') { should include 'ES_PATH_CONF=/etc/elasticsearch' }
  end
end
