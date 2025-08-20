FROM ruby:3.4
# TODO https://github.com/stve/silencer/issues/38
RUN gem install 'rack:~>3.1.16' sinatra rackup puma silencer
COPY wkhtmltopdf_asset_pack_locating_server /usr/bin/
CMD wkhtmltopdf_asset_pack_locating_server
