# frozen_string_literal: true

# Allow request specs to use localhost so Host Authorization permits the request.
# RSpec defaults to www.example.com which must be explicitly allowed in test.
RSpec.configure do |config|
  config.before(type: :request) do
    host! "localhost"
  end
end
