require "spec_helper"
require "tmpdir"
require "fileutils"
require "digest"

describe Sitepress::Compiler::Files do
  let(:site) { Sitepress.site }
  let(:build_path) { Pathname.new(Dir::tmpdir).join("build") }
  # Write compiler output to /dev/null so our test output remains clean.
  let(:stdout) { File.open(File::NULL, "w")  }
  subject { Sitepress::Compiler::Files.new(site: site, stdout: stdout, root_path: build_path) }
  describe "#compile" do
    before { FileUtils.mkdir_p(build_path) }
    after { FileUtils.rm_rf(build_path) }
    it "writes files to build_path" do
      subject.compile
      # 4 pages plus the images/ directory holding pages/images/dot.gif.
      expect(Dir.glob(build_path.join("**")).size).to eql(5)
    end

    it "writes non-renderable files at their plain and digested paths" do
      subject.compile
      source = Rails.root.join("app/content/pages/images/dot.gif")
      digest = Digest::SHA256.file(source).hexdigest[0, 8]
      expect(File.binread(build_path.join("images/dot.gif"))).to eq(File.binread(source))
      expect(File.binread(build_path.join("images/dot-#{digest}.gif"))).to eq(File.binread(source))
    end

    it "writes no digested copies of text files or files without an extension" do
      subject.compile
      expect(Dir.glob(build_path.join("images/notes-*"))).to be_empty
      expect(Dir.glob(build_path.join("images/NOTICE-*"))).to be_empty
    end
    
    it "writes a file that looks digested as a plain copy and gives it its own digested copy" do
      subject.compile
      source = Rails.root.join("app/content/pages/images/pair-0123abcd.gif")
      digest = Digest::SHA256.file(source).hexdigest[0, 8]
      expect(File.binread(build_path.join("images/pair-0123abcd.gif"))).to eq(File.binread(source))
      expect(File.binread(build_path.join("images/pair-0123abcd-#{digest}.gif"))).to eq(File.binread(source))
    end

    context "when a non-renderable file has its node's default format" do
      # With JSON as the default format, pages/data.json is served at /data
      # and built to data/index.json, but its digested URL is /data-<digest>.
      let(:pages_path) { Pathname.new(Dir.mktmpdir).join("pages") }
      let(:site) do
        Sitepress::Site.new(root_path: pages_path.dirname).tap do |site|
          root = Sitepress::Node.new(default_format: :json)
          root << Sitepress::Directory.new(pages_path)
          allow(site).to receive(:root).and_return(root)
        end
      end
      before do
        FileUtils.mkdir_p(pages_path)
        File.write(pages_path.join("data.json"), "{}")
      end
      after { FileUtils.rm_rf(pages_path.dirname) }

      it "writes the digested copy at its digested request path" do
        resource = site.get("/data")
        expect(resource.renderable?).to be false
        subject.compile
        expect(build_path.join("data/index.json")).to exist
        expect(build_path.join(resource.digested_request_path.delete_prefix("/"))).to exist
      end
    end
  end
end
