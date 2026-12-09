# frozen_string_literal: true

require 'spec_helper'

describe 'extended_stdlib::http_get' do
  let(:success_response) do
    Net::HTTPOK.new('1.1', '200', 'OK').tap { |response| allow(response).to receive(:body).and_return('foobar') }
  end

  context 'with a successful response' do
    before(:each) { allow_any_instance_of(Net::HTTP).to receive(:request).and_return(success_response) }

    it { is_expected.to run.with_params('www.example.com', '/').and_return('foobar') }
    it { is_expected.to run.with_params('http://www.example.com', '/todos/1').and_return('foobar') }
    it { is_expected.to run.with_params('https://www.example.com', '/', 8443).and_return('foobar') }
  end

  context 'with an unsuccessful response' do
    before(:each) { allow_any_instance_of(Net::HTTP).to receive(:request).and_return(Net::HTTPNotFound.new('1.1', '404', 'Not Found')) }

    it { is_expected.to run.with_params('www.example.com', '/missing').and_raise_error(Puppet::Error, %r{failed with HTTP status 404}) }
  end

  context 'with a connection failure' do
    before(:each) { allow_any_instance_of(Net::HTTP).to receive(:request).and_raise(SocketError, 'getaddrinfo failed') }

    it { is_expected.to run.with_params('www.example.com', '/').and_raise_error(Puppet::Error, %r{getaddrinfo failed}) }
  end

  context 'with an unsupported scheme' do
    it { is_expected.to run.with_params('ftp://www.example.com', '/').and_raise_error(Puppet::Error, %r{http or https scheme}) }
  end
end
