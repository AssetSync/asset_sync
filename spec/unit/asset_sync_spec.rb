require File.dirname(__FILE__) + '/../spec_helper'

describe AssetSync do
  include_context "mock Rails without_yml"

  describe 'with initializer' do
    before(:each) do
      AssetSync.config = AssetSync::Config.new
      AssetSync.configure do |config|
        config.fog_provider = 'AWS'
        config.aws_access_key_id = 'aaaa'
        config.aws_secret_access_key = 'bbbb'
        config.fog_directory = 'mybucket'
        config.fog_region = 'eu-west-1'
        config.fog_path_style = 'true'
        config.existing_remote_files = "keep"
      end
    end

    it "should default to running on precompile" do
      expect(AssetSync.config.run_on_precompile).to be_truthy
    end

    it "should default AssetSync to enabled" do
      expect(AssetSync.config.enabled?).to be_truthy
      expect(AssetSync.enabled?).to be_truthy
    end

    it "should configure provider as AWS" do
      expect(AssetSync.config.fog_provider).to eq('AWS')
      expect(AssetSync.config).to be_aws
    end

    it "should should keep existing remote files" do
      expect(AssetSync.config.existing_remote_files?).to eq(true)
    end

    it "should configure aws_access_key" do
      expect(AssetSync.config.aws_access_key_id).to eq("aaaa")
    end

    it "should configure aws_secret_access_key" do
      expect(AssetSync.config.aws_secret_access_key).to eq("bbbb")
    end

    it "should configure aws_access_key" do
      expect(AssetSync.config.fog_directory).to eq("mybucket")
    end

    it "should configure fog_region" do
      expect(AssetSync.config.fog_region).to eq("eu-west-1")
    end

    it "should configure path_style" do
      expect(AssetSync.config.fog_path_style).to be_truthy
    end

    it "should configure existing_remote_files" do
      expect(AssetSync.config.existing_remote_files).to eq("keep")
    end

    it "should default compression to nil" do
      expect(AssetSync.config.compression).to be_nil
    end

    it "should default manifest to false" do
      expect(AssetSync.config.manifest).to be_falsey
    end

    it "should default log_silently to true" do
      expect(AssetSync.config.log_silently).to be_truthy
    end

    it "log_silently? should reflect the configuration" do
      AssetSync.config.log_silently = false
      expect(AssetSync.config.log_silently?).to eq(false)
    end

    it "log_silently? should always be true if ENV['RAILS_GROUPS'] == 'assets'" do
      AssetSync.config.log_silently = false
      allow(ENV).to receive(:[]).with('RAILS_GROUPS').and_return('assets')

      expect(AssetSync.config.log_silently?).to eq(false)
    end

    it "should default cdn_distribution_id to nil" do
      expect(AssetSync.config.cdn_distribution_id).to be_nil
    end

    it "should default invalidate to empty array" do
      expect(AssetSync.config.invalidate).to eq([])
    end

    it "should default asset_regexps to empty array" do
      expect(AssetSync.config.cache_asset_regexps).to eq([])
    end

    it "should default remote_file_list_remote_path to nil" do
      expect(AssetSync.config.remote_file_list_remote_path).to be_nil
    end
  end

  describe 'from yml' do
    before(:each) do
      set_rails_root('aws_with_yml')
      AssetSync.config = AssetSync::Config.new
    end

    it "should default AssetSync to enabled" do
      expect(AssetSync.config.enabled?).to be_truthy
      expect(AssetSync.enabled?).to be_truthy
    end

    it "should configure run_on_precompile" do
      expect(AssetSync.config.run_on_precompile).to be_falsey
    end

    it "should configure aws_access_key_id" do
      expect(AssetSync.config.aws_access_key_id).to eq("xxxx")
    end

    it "should configure aws_secret_access_key" do
      expect(AssetSync.config.aws_secret_access_key).to eq("zzzz")
    end

    it "should configure fog_directory" do
      expect(AssetSync.config.fog_directory).to eq("rails_app_test")
    end

    it "should configure fog_region" do
      expect(AssetSync.config.fog_region).to eq("eu-west-1")
    end

    it "should configure path_style" do
      expect(AssetSync.config.fog_path_style).to be_truthy
    end

    it "should configure existing_remote_files" do
      expect(AssetSync.config.existing_remote_files).to eq("keep")
    end

    it "should default compression to nil" do
      expect(AssetSync.config.compression).to be_nil
    end

    it "should default manifest to false" do
      expect(AssetSync.config.manifest).to be_falsey
    end

    it "should default asset_regexps to match regexps" do
      expect(AssetSync.config.cache_asset_regexps).to eq(['cache_me.js', /cache_some\.\d{8}\.css/])
    end
  end

  describe 'from yml, exporting to a mobile hybrid development directory' do
    before(:each) do
      Rails.env.replace('hybrid')
      set_rails_root('aws_with_yml')
      AssetSync.config = AssetSync::Config.new
    end

    it "should be disabled" do
      expect{ AssetSync.sync }.not_to raise_error
    end

    after(:each) do
      Rails.env.replace('test')
    end
  end

  describe 'with no configuration' do
    before(:each) do
      AssetSync.config = AssetSync::Config.new
    end

    it "should be invalid" do
      expect{ AssetSync.sync }.to raise_error(::AssetSync::Config::Invalid)
    end
  end

  describe "with no other configuration than enabled = false" do
    before(:each) do
      AssetSync.config = AssetSync::Config.new
      AssetSync.configure do |config|
        config.enabled = false
      end
    end

    it "should do nothing, without complaining" do
      expect{ AssetSync.sync }.not_to raise_error
    end
  end

  describe 'with fail_silent configuration' do
    before(:each) do
      allow(AssetSync).to receive(:stderr).and_return(@stderr = StringIO.new)
      AssetSync.config = AssetSync::Config.new
      AssetSync.configure do |config|
        config.fail_silently = true
      end
    end

    it "should not raise an invalid exception" do
      expect{ AssetSync.sync }.not_to raise_error
    end

    it "should output a warning to stderr" do
      AssetSync.sync
      expect(@stderr.string).to match(/can't be blank/)
    end
  end

  describe 'with disabled config' do
    before(:each) do
      allow(AssetSync).to receive(:stderr).and_return(@stderr = StringIO.new)
      AssetSync.config = AssetSync::Config.new
      AssetSync.configure do |config|
        config.enabled = false
      end
    end

    it "should not raise an invalid exception" do
      expect{ AssetSync.sync }.not_to raise_error
    end
  end

  describe 'with gzip_compression enabled' do
    before(:each) do
      AssetSync.config = AssetSync::Config.new
      AssetSync.config.gzip_compression = true
    end

    it "config.compression should be 'gz'" do
      expect(AssetSync.config.compression).to eq("gz")
    end
  end

  describe 'with gzip_compression in yml' do
    let(:config) { AssetSync::Config.new }

    it "config.compression should be 'gz' when true" do
      allow(config).to receive(:yml).and_return("gzip_compression" => true)
      config.load_yml!
      expect(config.compression).to eq("gz")
    end

    it "config.compression should be nil when false" do
      allow(config).to receive(:yml).and_return("gzip_compression" => false)
      config.load_yml!
      expect(config.compression).to be_nil
    end
  end

  describe 'with manifest enabled' do
    before(:each) do
      AssetSync.config = AssetSync::Config.new
      AssetSync.config.manifest = true
    end

    it "config.manifest should be true" do
      expect(AssetSync.config.manifest).to be_truthy
    end

    it "config.manifest_path should default to public/assets.." do
      expect(AssetSync.config.manifest_path).to match(/public\/assets\/manifest.yml/)
    end

    it "config.manifest_path should default to public/assets.." do
      Rails.application.config.assets.manifest = "/var/assets"
      expect(AssetSync.config.manifest_path).to eq("/var/assets/manifest.yml")
    end

    it "config.manifest_path should default to public/custom_assets.." do
      Rails.application.config.assets.prefix = 'custom_assets'
      expect(AssetSync.config.manifest_path).to match(/public\/custom_assets\/manifest.yml/)
    end

    it "config.manifest_path should point to explicit path" do
      Rails.application.config.assets.manifest = 'config/manifest.json'
      expect(AssetSync.config.manifest_path).to start_with('config/manifest.json')
    end
  end

  describe 'with cache_asset_regexps' do
    before(:each) do
      AssetSync.config = AssetSync::Config.new
    end

    it "config.cache_asset_regexp should set cache_asset_regexps" do
      AssetSync.config.cache_asset_regexp = /\.[a-f0-9]{8}/i
      expect(AssetSync.config.cache_asset_regexps.size).to eq(1)
      expect(AssetSync.config.cache_asset_regexps[0]).to eq(/\.[a-f0-9]{8}/i)
    end

    it "set cache_asset_regexps" do
      AssetSync.config.cache_asset_regexps = ["app.abc123.js", /\.[a-f0-9]{10}/i]
      expect(AssetSync.config.cache_asset_regexps.size).to eq(2)
      expect(AssetSync.config.cache_asset_regexps).to eq(["app.abc123.js", /\.[a-f0-9]{10}/i])
    end
  end

  describe 'with fog_options' do
    before(:each) do
      AssetSync.config = AssetSync::Config.new
      AssetSync.configure do |config|
        config.fog_provider = 'AWS'
        config.fog_region = 'eu-west-1'
        config.fog_path_style = 'true'
        config.fog_options = { enable_signature_v4_streaming: true }
      end
    end

    it "assigns fog_options" do
      AssetSync.config.fog_options = { enable_signature_v4_streaming: true }
      expect(AssetSync.config.fog_options).to include(
        provider: 'AWS',
        region: 'eu-west-1',
        path_style: 'true',
        enable_signature_v4_streaming: true,
      )
    end
  end

  describe 'persistent connections' do
    before(:each) do
      AssetSync.config = AssetSync::Config.new
    end

    {
      'AWS' => { aws_access_key_id: 'aaaa', aws_secret_access_key: 'bbbb' },
      'Rackspace' => { rackspace_username: 'aaaa', rackspace_api_key: 'bbbb' },
      'Google with access keys' => { fog_provider: 'Google', google_storage_access_key_id: 'aaaa', google_storage_secret_access_key: 'bbbb' },
    }.each do |provider, settings|
      it "keeps connections open on #{provider}" do
        AssetSync.config.fog_provider = provider
        settings.each { |key, value| AssetSync.config.public_send("#{key}=", value) }
        expect(AssetSync.config.fog_options).to include(persistent: true)
      end
    end

    {
      'Google with a service account' => { fog_provider: 'Google', google_json_key_string: '{}', google_project: 'project' },
      'AzureRM' => { azure_storage_account_name: 'aaaa', azure_storage_access_key: 'bbbb' },
      'Backblaze' => { b2_key_id: 'aaaa', b2_key_token: 'bbbb', b2_bucket_id: 'cccc' },
    }.each do |provider, settings|
      it "does not pass the persistent option to #{provider}, which does not recognize it" do
        AssetSync.config.fog_provider = provider
        settings.each { |key, value| AssetSync.config.public_send("#{key}=", value) }
        expect(AssetSync.config.fog_options).not_to have_key(:persistent)
      end
    end

    it "lets fog_options turn persistent connections off" do
      AssetSync.config.fog_provider = 'AWS'
      AssetSync.config.fog_options = { persistent: false }
      expect(AssetSync.config.fog_options).to include(persistent: false)
    end
  end

  describe 'with invalid yml' do
    before(:each) do
      set_rails_root('with_invalid_yml')
    end

    it "an error" do
      expect{ AssetSync::Config.new }.to raise_error(Psych::SyntaxError)
    end
  end

  describe 'FogPublicValue' do
    describe "#to_bool" do
      it "true should be converted to true" do
        expect(AssetSync::Config::FogPublicValue.new(true).to_bool).to be_truthy
      end
      it "false should be converted to false" do
        expect(AssetSync::Config::FogPublicValue.new(false).to_bool).to be_falsey
      end
      it "nil should be converted to false" do
        expect(AssetSync::Config::FogPublicValue.new(nil).to_bool).to be_falsey
      end
      it "'default' should be converted to false" do
        expect(AssetSync::Config::FogPublicValue.new("default").to_bool).to be_truthy
      end
    end

    describe "#use_explicit_value?" do
      it "true should be converted to true" do
        expect(AssetSync::Config::FogPublicValue.new(true).use_explicit_value?).to be_truthy
      end
      it "false should be converted to true" do
        expect(AssetSync::Config::FogPublicValue.new(false).use_explicit_value?).to be_truthy
      end
      it "nil should be converted to true" do
        expect(AssetSync::Config::FogPublicValue.new(nil).use_explicit_value?).to be_truthy
      end
      it "'default' should be converted to false" do
        expect(AssetSync::Config::FogPublicValue.new("default").use_explicit_value?).to be_falsey
      end
    end
  end
end
