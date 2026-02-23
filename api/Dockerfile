FROM ruby:3.2.2-alpine

RUN apk add --update --no-cache \
    build-base \
    postgresql-dev \
    postgresql-client \
    tzdata \
    bash

WORKDIR /api

COPY Gemfile Gemfile.lock ./

RUN bundle install

COPY . .

COPY entrypoints/docker-entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/docker-entrypoint.sh

EXPOSE 3000

ENTRYPOINT ["docker-entrypoint.sh"]

CMD ["rails", "server", "-b", "0.0.0.0"]
