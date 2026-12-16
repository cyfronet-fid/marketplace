# frozen_string_literal: true

# The files config/breadcrumbs/**/*.rb of the frontend directories are loaded
# after the repository's config/breadcrumbs: first the frontend of the variant,
# then the directory of the node. Gretel keeps one block per crumb name and the
# last loaded file wins, so a crumb defined there replaces the repository's
# crumb with the same name. Crumbs the directories do not redefine keep coming
# from the repository.
Gretel.breadcrumb_paths += Rails.application.config.frontend_directories.patterns("config/breadcrumbs/**/*.rb")
