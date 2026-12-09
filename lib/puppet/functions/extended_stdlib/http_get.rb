# frozen_string_literal: true

require 'net/http'
require 'openssl'
require 'uri'

# Sends a GET request and returns the HTTP response body as a String.
Puppet::Functions.create_function(:"extended_stdlib::http_get") do
  # @param hostname The hostname (URI optional) for the endpoint. The URI scheme must be http or https (default: http).
  # @param path The path after the hostname for the endpoint.
  # @param port The HTTP port for the endpoint (default: 80 for http, 443 for https).
  # @return [String] The HTTP response body from the GET request.
  # @example Returns a response body from a GET reqest.
  #   http_get('http://jsonplaceholder.typicode.com', '/todos/1') =>
  #   {
  #     "userId": 1,
  #     "id": 1,
  #     "title": "delectus aut autem",
  #     "completed": false
  #   }
  dispatch :http_get do
    param 'String', :hostname
    param 'String', :path
    optional_param 'Integer', :port
    return_type 'String'
  end

  def http_get(hostname, path, port = nil)
    # parse the hostname as a uri, and default to the http scheme if none is present
    uri = URI.parse(hostname.include?('://') ? hostname : "http://#{hostname}")
    raise Puppet::Error, _('The hostname must be a valid host with an http or https scheme.') unless uri.is_a?(URI::HTTP) && !uri.host.nil?

    # setup the connection with tls for the https scheme
    http = Net::HTTP.new(uri.host, port || uri.port)
    http.use_ssl = uri.scheme == 'https'

    # send the request and validate the response status
    response = http.request(Net::HTTP::Get.new(path))
    raise Puppet::Error, _("The GET request to #{uri.host}#{path} failed with HTTP status #{response.code}.") unless response.is_a?(Net::HTTPSuccess)

    # an empty body (e.g. status 204) is nil, which would violate the return type
    response.body.to_s
  rescue URI::InvalidURIError, SocketError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError => err
    raise Puppet::Error, _("The GET request to #{hostname}#{path} failed: #{err.message}")
  end
end
