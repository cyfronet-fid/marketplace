# Stage 0: Build arguments
ARG RUBY_VERSION=3.3.14
# One image per variant (config/variants.yml). The variant is fixed at build
# time, because assets:precompile reads it. MARKETPLACE_VARIANT has no default:
# assets:precompile refuses to run without it. The variant also selects the
# frontend, customization/<variant>. Example:
#   docker build --build-arg MARKETPLACE_VARIANT=whitelabel .
# CUSTOMIZATION_PATH is the customization directory of a node
# (docs/customization.md). It stays empty in the images of the repository: a
# node mounts its directory and sets the variable on the container. A node that
# builds its own image can give the variable as a build argument. Then the
# JavaScript, the stylesheets and the images of the directory are in the build.
ARG MARKETPLACE_VARIANT
ARG CUSTOMIZATION_PATH=""

# Stage 1: Dependencies. Also the image of the local development deploy
# (lib/versions/docker-compose-local-dev.yml, target deps): the working tree
# is mounted over /marketplace, and the development gems and node modules
# complete the volumes at the start of the container.
FROM ruby:${RUBY_VERSION}-alpine AS deps
ARG MARKETPLACE_VARIANT
ARG CUSTOMIZATION_PATH

# Setting environment variables
ENV RAILS_ENV=production \
    RACK_ENV=production \
    MARKETPLACE_VARIANT=${MARKETPLACE_VARIANT} \
    CUSTOMIZATION_PATH=${CUSTOMIZATION_PATH} \
    BUNDLE_WITHOUT="development:test" \
    BUNDLE_JOBS=4 \
    BUNDLE_RETRY=3

# Installing necessary packages for compilation
# libffi-dev: the development gems (fiddle, listen) compile against it at the
# start of the local development containers
RUN apk add --no-cache \
    build-base \
    tzdata \
    postgresql-dev \
    postgresql-client \
    zlib-dev \
    libxml2-dev \
    libxslt-dev \
    libffi-dev \
    nodejs \
    npm \
    yajl \
    librsvg \
    rsvg-convert \
    vips \
    imagemagick \
    shared-mime-info

# Installing yarn via npm
RUN npm install -g yarn

# Installing gems needed for building
RUN gem install bundler -v "$(grep -A 1 "BUNDLED WITH" Gemfile.lock | tail -n 1 | tr -d ' ')" --no-document
RUN gem install foreman --no-document

# Creating application directory
WORKDIR /marketplace

# Copying dependency files
COPY Gemfile Gemfile.lock ./
COPY package.json yarn.lock ./

# Installing dependencies - using system path instead of deployment mode
RUN bundle config set --local without 'development test' && \
    bundle install --jobs=4 && \
    yarn install --production --frozen-lockfile

# Stage 2: Building the application
FROM deps AS builder

# Copying application code
COPY . /marketplace

# Compiling assets (.env.build: dummy values for variables that are mandatory at boot)
RUN set -a && . ./.env.build && set +a && \
    SECRET_KEY_BASE_DUMMY=1 ./bin/rake assets:precompile

# Stage 3: Final image
FROM ruby:${RUBY_VERSION}-alpine
ARG MARKETPLACE_VARIANT
ARG CUSTOMIZATION_PATH

# Setting environment variables
# The image does not set RAILS_LOG_TO_STDOUT: Rails writes the JSON log
# entries to log/production.jsonl in the container, with rotation. An
# instance with a log collector sets RAILS_LOG_TO_STDOUT=true: the collector
# reads the JSON entries from the output of the container.
ENV RAILS_ENV=production \
    RACK_ENV=production \
    MARKETPLACE_VARIANT=${MARKETPLACE_VARIANT} \
    CUSTOMIZATION_PATH=${CUSTOMIZATION_PATH} \
    RAILS_SERVE_STATIC_FILES=true

# Installing only required production packages
RUN apk add --no-cache \
    tzdata \
    postgresql-client \
    vips-tools \
    imagemagick \
    shared-mime-info \
    nodejs \
    librsvg \
    rsvg-convert \
    yajl \
    bash

# Creating non-root user
RUN addgroup -S app && \
    adduser -S -G app app

# Creating directory structure
RUN mkdir -p /marketplace/tmp/pids /marketplace/log /marketplace/public && \
    chown -R app:app /marketplace

# Setting working directory
WORKDIR /marketplace

# Copying gems from builder stage - ensuring all paths are properly copied
COPY --from=builder /usr/local/bundle /usr/local/bundle
COPY --from=builder /marketplace /marketplace

# Ensure permissions are correct
RUN chown -R app:app /marketplace

# Switching to non-root user
USER app

# Exposing port
EXPOSE 3000

# Running the server
CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]