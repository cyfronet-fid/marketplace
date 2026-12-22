# frozen_string_literal: true

namespace :gettext do
  def files_to_translate
    files = Dir.glob("{app,lib,config,locale}/**/*.{rb,erb,haml,slim}")
    files + Rails.application.config.frontend_directories.files("**/*.{rb,erb,haml,slim}").map(&:to_s)
  end
end
