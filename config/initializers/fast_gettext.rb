# frozen_string_literal: true

# The gettext catalogues do not merge: the first directory with a locale/
# subdirectory supplies all the gettext texts.
locale_path = Rails.application.config.frontend_directories.paths("locale").first || "locale"

FastGettext.add_text_domain "marketplace", path: locale_path.to_s, type: :po
FastGettext.default_available_locales = ["en"]
FastGettext.default_text_domain = "marketplace"
