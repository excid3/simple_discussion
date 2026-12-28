require "open-uri"
require "net/http"

module SimpleDiscussion
  class Slack
    # Rails 7.2 removed secrets
    def self.webhook_url
      app = Rails.application
      (app.respond_to?(:secrets) ? app.secrets : app.credentials).simple_discussion_slack_url
    end

    # Stops text from users being read as links or mentions like <!channel>
    def self.escape(text)
      text.to_s.gsub(/[&<>]/, "&" => "&amp;", "<" => "&lt;", ">" => "&gt;")
    end

    attr_reader :url

    def initialize(url)
      @url = url
    end

    def post(payload)
      uri = URI.parse(url)
      request = Net::HTTP::Post.new(uri)
      req_options = {use_ssl: uri.scheme == "https"}
      request.set_form_data(payload: payload.to_json)
      Net::HTTP.start(uri.hostname, uri.port, req_options) do |http|
        http.request(request)
      end
    end
  end
end
