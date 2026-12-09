# frozen_string_literal: true

require "rails_helper"
require "puma/cli"
require "tmpdir"

# The .env files of config/puma.rb, in a process of its own. Each example
# builds the command line interface of Puma in a new process, with the
# arguments and the environment variables of the context. Puma reads
# config/puma.rb and does not start the server. Then the process writes if the
# dotenv gem is loaded. The dotenv gem is in the development and test groups
# only: a production start must not load the gem.
RSpec.describe Puma::CLI do
  let(:output_path) { File.join(Dir.mktmpdir, "output.log") }
  let(:output) { File.read(output_path) }

  after { FileUtils.remove_entry(File.dirname(output_path)) }

  describe "the .env files of config/puma.rb" do
    context "with the option -e production and without RAILS_ENV" do
      let(:script) { <<~RUBY }
        require "puma/cli"
        Puma::CLI.new(%w[-e production -C config/puma.rb])
        puts "dotenv loaded: \#{!defined?(Dotenv).nil?}"
      RUBY

      before do
        system(
          { "RAILS_ENV" => nil, "RACK_ENV" => nil, "APP_ENV" => nil },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "does not load the dotenv gem" do
        expect(output).to end_with("dotenv loaded: false\n")
      end
    end

    context "with RAILS_ENV=production and without the option -e" do
      let(:script) { <<~RUBY }
        require "puma/cli"
        Puma::CLI.new(%w[-C config/puma.rb])
        puts "dotenv loaded: \#{!defined?(Dotenv).nil?}"
      RUBY

      before do
        system(
          { "RAILS_ENV" => "production", "RACK_ENV" => nil, "APP_ENV" => nil },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "does not load the dotenv gem" do
        expect(output).to end_with("dotenv loaded: false\n")
      end
    end

    context "without the option -e and without RAILS_ENV" do
      let(:script) { <<~RUBY }
        require "puma/cli"
        Puma::CLI.new(%w[-C config/puma.rb])
        puts "dotenv loaded: \#{!defined?(Dotenv).nil?}"
      RUBY

      before do
        system(
          { "RAILS_ENV" => nil, "RACK_ENV" => nil, "APP_ENV" => nil },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "loads the dotenv gem for the development environment" do
        expect(output).to end_with("dotenv loaded: true\n")
      end
    end

    # Rails reads RAILS_ENV before the environment of Puma: the environment of
    # Rails is development, and Rails loads the .env files too.
    context "with the option -e production and RAILS_ENV=development" do
      let(:script) { <<~RUBY }
        require "puma/cli"
        Puma::CLI.new(%w[-e production -C config/puma.rb])
        puts "dotenv loaded: \#{!defined?(Dotenv).nil?}"
      RUBY

      before do
        system(
          { "RAILS_ENV" => "development", "RACK_ENV" => nil, "APP_ENV" => nil },
          RbConfig.ruby,
          "-e",
          script,
          chdir: Rails.root.to_s,
          out: output_path,
          exception: true
        )
      end

      it "loads the dotenv gem for the development environment" do
        expect(output).to end_with("dotenv loaded: true\n")
      end
    end
  end
end
