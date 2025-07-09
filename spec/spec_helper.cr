require "spec"
require "../src/kemal-meta"

# Helper para criar contexto HTTP mock
def create_mock_context(headers = {} of String => String)
  request = HTTP::Request.new("GET", "/")
  headers.each { |key, value| request.headers[key] = value }

  response = HTTP::Server::Response.new(IO::Memory.new)
  HTTP::Server::Context.new(request, response)
end

def create_context(method : String, path : String, headers = {} of String => String)
  request = HTTP::Request.new(method, path)
  headers.each { |key, value| request.headers[key] = value }

  response = HTTP::Server::Response.new(IO::Memory.new)
  HTTP::Server::Context.new(request, response)
end

# Helper para limpar configuração entre testes
def reset_config
  Kemal::Meta.reset_config!
end

# Extension for HTTP::Server::Context to support meta_tags
class HTTP::Server::Context
  property meta_tags : Kemal::Meta::Collection?
end

def extract_ip_address(remote_address : Socket::Address?) : String?
  case remote_address
  when Socket::IPAddress
    remote_address.address
  when Socket::UNIXAddress
    "127.0.0.1" # Default for unix sockets in tests
  else
    nil
  end
end