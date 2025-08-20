FROM node:22 AS node_builder

WORKDIR /build

COPY package.json yarn.lock ./

RUN yarn install --immutable


FROM ruby:3.4-bookworm

# NOTE no idea why `< /dev/null` is not enough
ENV DEBIAN_FRONTEND=noninteractive
RUN apt update -qq && apt install -y wkhtmltopdf curl libjemalloc2 libvips sqlite3 < /dev/null && rm -rf /var/lib/apt/lists /var/cache/apt/archives
# TODO don't ask... the base Ruby image's node version is too low... somehow...
RUN bash -ec 'cd /tmp; curl -LO https://nodejs.org/dist/v22.17.0/node-v22.17.0-linux-x64.tar.xz; tar xJf node-v22.17.0-linux-x64.tar.xz; cp -r node-v22.17.0-linux-x64/{bin,include,lib,share} /usr/; npm install -g yarn'

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle install && bundle exec bootsnap precompile --gemfile

RUN mkdir /var/app
ENV RAILS_VAR_PATH=/var/app

COPY --from=node_builder /build/node_modules /var/app/node_modules

# NOTE the source contains symlinks to $RAILS_VAR_PATH
RUN mv tmp /var/app/
COPY . .
RUN bundle exec bootsnap precompile app/ lib/

# TODO Well, this slows down things in dev/test a bit, now don't it?
# TODO Also, this requires all the node stuff above...
RUN RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 RAILS_LOG_TO_STDOUT=y NODE_OPTIONS=--openssl-legacy-provider bin/rails assets:precompile

# NOTE the "OG" 'docker-entrypoint' business is deprecated,
# using higher-level ops to "prep the db" (e.g. see docker-compose.yml)
ENTRYPOINT ["bundle", "exec"]

ENV RAILS_SERVE_STATIC_FILES=y
ENV PORT=80

CMD ["sh", "-c", "bin/rails server -b 0.0.0.0 -p $PORT"]
