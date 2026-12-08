require "spec_helper"
require "rake"
require "tmpdir"

# The README documents `rake sitepress:compile` and friends for host Rails
# apps. Those tasks have to be loaded by the engine; the dummy app's
# Rakefile only calls `Rails.application.load_tasks`, like any Rails app.
describe "Sitepress rake tasks" do
  before(:all) do
    Rails.application.load_tasks unless Rake::Task.task_defined?("sitepress:compile")
  end

  # spec_helper.rb resets Sitepress.configuration (and with it the sites
  # registry) after every example, so re-register the secondary site the
  # dummy initializer adds at boot.
  let(:secondary_path) { Rails.root.join("app/content/secondary").to_s }

  before do
    unless Sitepress.sites.any? { |s| s.root_path.to_s == secondary_path }
      Sitepress.sites << Sitepress::Site.new(root_path: secondary_path)
    end
  end

  %w[sitepress:compile sitepress:sites sitepress:sites:compile].each do |task_name|
    it "defines #{task_name} in the host app" do
      expect(Rake::Task.task_defined?(task_name)).to be true
    end
  end

  describe "sitepress:compile" do
    let(:task) { Rake::Task["sitepress:compile"] }

    around do |example|
      Dir.mktmpdir do |dir|
        @output_path = dir
        original = ENV["OUTPUT_PATH"]
        ENV["OUTPUT_PATH"] = dir
        example.run
      ensure
        ENV["OUTPUT_PATH"] = original
      end
    end

    after { task.reenable }

    it "builds the site and prints the summary" do
      expect { task.invoke }.to output(/Compilation Summary\n  Sites:      1\n/).to_stdout
      expect(Dir.glob(File.join(@output_path, "**", "*.html"))).not_to be_empty
    end
  end

  describe "sitepress:sites:compile" do
    let(:task) { Rake::Task["sitepress:sites:compile"] }

    around do |example|
      Dir.mktmpdir do |dir|
        @output_path = dir
        original = ENV["OUTPUT_PATH"]
        ENV["OUTPUT_PATH"] = dir
        example.run
      ensure
        ENV["OUTPUT_PATH"] = original
      end
    end

    after { task.reenable }

    it "builds every registered site and prints the summary" do
      expect { task.invoke }.to output(/Compilation Summary\n  Sites:      2\n/).to_stdout
      ([Sitepress.site] + Sitepress.sites.to_a).each do |site|
        site_dir = File.join(@output_path, site.root_path.expand_path.basename.to_s)
        expect(Dir.glob(File.join(site_dir, "**", "*.html"))).not_to be_empty
      end
    end
  end

  describe "sitepress:sites" do
    let(:task) { Rake::Task["sitepress:sites"] }

    after { task.reenable }

    it "lists the default site and the registered sites" do
      expect { task.invoke }.to output(
        /Default:\n  #{Regexp.escape(Sitepress.site.root_path.to_s)}\n.*Registered \(1\):\n  - #{Regexp.escape(secondary_path)}\n/m
      ).to_stdout
    end
  end
end
