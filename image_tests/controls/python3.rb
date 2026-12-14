# copyright: 2018, The Authors

title "python3 checks"

describe bash('source /root/.bashrc && python3 --version') do
  its('exit_status') { should eq 0 }
  its('stdout') { should match(/^Python 3\.11\./) }
end

describe bash('pip3 --version') do
  its('exit_status') { should eq 0 }
  its('stdout') { should include '(python 3.11)' }
end

describe bash(%q{python3 -c 'import google.cloud.logging, mozdevice, zstandard; print(zstandard.__version__)'}) do
  its('exit_status') { should eq 0 }
  its('stdout') { should match(/^0\.22\.0$/) }
end
