# frozen_string_literal: true

require 'spec_helper'

describe 'ccs_software' do
  let(:node_params) { { 'site' => 'ls' } }

  on_supported_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) do
        facts
      end

      describe 'without any parameters' do
        it { is_expected.to compile.with_all_deps }

        %w[
          logging.properties
          ccsGlobal.properties
          udp_ccs.properties
        ].each do |f|
          it do
            is_expected.to contain_file("/etc/ccs/#{f}").with(
              ensure: 'file',
              owner: 'ccsadm',
              group: 'ccsadm',
              mode: '0664',
            )
          end
        end
      end

      context 'with apc_pdu' do
        let(:params) do
          {
            apc_pdu: true,
            apc_pdu_username: sensitive('someuser'),
            apc_pdu_password: sensitive('somepass'),
          }
        end

        it do
          is_expected.to contain_file('/etc/ccs/apc-pdu.properties').with_content(sensitive("# This file is managed by Puppet; changes may be overwritten
org.lsst.ccs.apc.passwd = somepass
org.lsst.ccs.apc.user = someuser
"))
        end
      end

      context 'with db_secrets' do
        let(:params) do
          {
            db_secrets: true,
            db_username: sensitive('someuser'),
            db_password: sensitive('somepass'),
          }
        end

        it do
          is_expected.to contain_file('/etc/ccs/ccsDbSecrets.properties')
            .with_content(sensitive(%r{^ccs_db.user=someuser$}))
            .with_content(sensitive(%r{^ccs_db.password=somepass$}))
        end
      end

      context 'with dbread_secrets' do
        let(:params) do
          {
            dbread_secrets: true,
            dbread_username: sensitive('readuser'),
            dbread_password: sensitive('readpass'),
            dbread_host: 'somehost.com',
            dbread_port: '1234',
            dbread_database: 'somedb',
          }
        end

        it do
          is_expected.to contain_file('/etc/ccs/ccsDbReadSecrets.properties')
            .with_content(sensitive(%r{^ccs_db.user=readuser$}))
            .with_content(sensitive(%r{^ccs_db.password=readpass$}))
            .with_content(sensitive(%r{^ccs_db.host=somehost.com$}))
            .with_content(sensitive(%r{^ccs_db.port=1234$}))
            .with_content(sensitive(%r{^ccs_db.database=somedb$}))
        end
      end

      context 'with payloads' do
        let(:params) do
          {
            payloads: true,
            payload_host: 'lsstcam-mcm.cp',
            payload_instrument: 'camera',
            payload_site: 'summit',
            payload_slack: sensitive('https://hooks.slack.com/services/foo/bar'),
            payload_squadcast: sensitive('https://api.squadcast.com/v2/incidents/api/foo/bar'),
          }
        end

        it do
          is_expected.to contain_file('/etc/ccs/ccsPayloads.properties').with_content(sensitive("# This file is managed by Puppet; changes may be overwritten
# ccsPayloads.properties for lsstcam-mcm.cp  (chain camera|camera-summit)
slack.payload=https://hooks.slack.com/services/foo/bar
squadcast.payload=https://api.squadcast.com/v2/incidents/api/foo/bar
"))
        end
      end
    end
  end
end
