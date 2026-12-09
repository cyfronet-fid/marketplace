# frozen_string_literal: true

require "rails_helper"
require "puma/cli"
require "tmpdir"

# The switch of the worker killer in config/puma.rb, in a process of its own.
# Each example builds the command line interface of Puma in a new process,
# with the value of PUMA_KILLER_ENABLE of the context. Puma reads
# config/puma.rb and does not start the server. Then the process writes the
# number of the before_fork hooks: the worker killer is the only hook.
RSpec.describe Puma::CLI do
  let(:output_path) { File.join(Dir.mktmpdir, "output.log") }
  let(:output) { File.read(output_path) }
  let(:script) { <<~RUBY }
    require "puma/cli"
    hooks = Puma::CLI.new(%w[-C config/puma.rb]).launcher.config.options[:before_fork]
    puts "before_fork hooks: \#{Array(hooks).size}"
  RUBY

  after { FileUtils.remove_entry(File.dirname(output_path)) }

  describe "the worker killer of config/puma.rb" do
    context "without PUMA_KILLER_ENABLE" do
      before do
        system(
          { "PUMA_KILLER_ENABLE" => nil },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          err: File::NULL,
          exception: true
        )
      end

      it "does not add the hook of the worker killer" do
        expect(output).to end_with("before_fork hooks: 0\n")
      end
    end

    context "with an empty PUMA_KILLER_ENABLE" do
      before do
        system(
          { "PUMA_KILLER_ENABLE" => "" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          err: File::NULL,
          exception: true
        )
      end

      it "does not add the hook of the worker killer" do
        expect(output).to end_with("before_fork hooks: 0\n")
      end
    end

    context "with spaces only in PUMA_KILLER_ENABLE" do
      before do
        system(
          { "PUMA_KILLER_ENABLE" => "  " },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          err: File::NULL,
          exception: true
        )
      end

      it "does not add the hook of the worker killer" do
        expect(output).to end_with("before_fork hooks: 0\n")
      end
    end

    context "with PUMA_KILLER_ENABLE=false" do
      before do
        system(
          { "PUMA_KILLER_ENABLE" => "false" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          err: File::NULL,
          exception: true
        )
      end

      it "does not add the hook of the worker killer" do
        expect(output).to end_with("before_fork hooks: 0\n")
      end
    end

    context "with PUMA_KILLER_ENABLE=true" do
      before do
        system(
          { "PUMA_KILLER_ENABLE" => "true" },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          err: File::NULL,
          exception: true
        )
      end

      it "adds the hook of the worker killer" do
        expect(output).to end_with("before_fork hooks: 1\n")
      end
    end
  end
end
