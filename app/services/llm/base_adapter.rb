require "json"
require "net/http"

module Llm
  class BaseAdapter
    RETRYABLE_HTTP_STATUSES = [429, 500, 502, 503, 504].freeze
    RETRY_ATTEMPTS = 3

    RetryableRequestError = Class.new(StandardError)

    def initialize(api_key:)
      @api_key = api_key
    end

    def generate(prompt:, model: default_model, temperature: nil, max_tokens: nil)
      if circuit_breaker.open?
        raise "#{provider_name} temporarily unavailable due to circuit breaker"
      end

      body = build_request_body(prompt:, model:, temperature:, max_tokens:)
      response = with_retry { perform_request(body:, model:) }

      circuit_breaker.record_success

      Response.new(
        success?: true,
        content: extract_content(response),
        provider: provider_name,
        model:,
        raw: response,
        error: nil
      )
    rescue StandardError => e
      circuit_breaker.record_failure

      Response.new(
        success?: false,
        content: nil,
        provider: provider_name,
        model:,
        raw: nil,
        error: e.message
      )
    end

    def default_model_name
      default_model
    end

    private

    attr_reader :api_key

    def provider_name
      self.class.name.demodulize.sub("Adapter", "").underscore
    end

    def perform_request(body:, model:)
      uri = request_uri(model:)
      request = Net::HTTP::Post.new(uri)

      headers.each { |header, value| request[header] = value }
      request.body = JSON.generate(body)

      http_response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
        http.request(request)
      end

      parsed_body = JSON.parse(http_response.body)
      return parsed_body if http_response.is_a?(Net::HTTPSuccess)

      if RETRYABLE_HTTP_STATUSES.include?(http_response.code.to_i)
        raise RetryableRequestError, "#{provider_name} request failed with status #{http_response.code}"
      end

      raise "#{provider_name} request failed: #{parsed_body.inspect}"
    rescue JSON::ParserError
      raise "#{provider_name} request failed with non-JSON response"
    rescue Net::ReadTimeout, Net::OpenTimeout, Errno::ECONNREFUSED, SocketError => e
      raise RetryableRequestError, e.message
    end

    def with_retry
      attempts = 0

      begin
        attempts += 1
        yield
      rescue RetryableRequestError
        raise if attempts >= RETRY_ATTEMPTS

        sleep(0.1 * attempts)
        retry
      end
    end

    def circuit_breaker
      @circuit_breaker ||= CircuitBreaker.new(provider: provider_name)
    end

    def headers
      {
        "Content-Type" => "application/json",
        "Authorization" => "Bearer #{api_key}"
      }
    end

    def default_model
      raise NotImplementedError
    end

    def request_uri(model:)
      raise NotImplementedError
    end

    def build_request_body(prompt:, model:, temperature:, max_tokens:)
      raise NotImplementedError
    end

    def extract_content(response)
      raise NotImplementedError
    end
  end
end
