title 'Taskcluster worker binaries'

describe command('/usr/local/bin/generic-worker --short-version') do
  its('exit_status') { should eq 0 }
  its('stdout') { should match(/^v?118\.1\.0$/) }
end

%w[livelog taskcluster-proxy].each do |binary|
  describe file("/usr/local/bin/#{binary}") do
    it { should be_executable }
  end
end

describe file('/usr/local/bin/start-worker') do
  it { should_not exist }
end
