require "kemal"
require "./kemal-meta/config"
require "./kemal-meta/collection"
require "./kemal-meta/geo_location"
require "./kemal-meta/renderer"

module Kemal::Meta
  VERSION = "0.1.0"

  @@config : Config?

  # Configura o shard
  def self.configure(&)
    yield config
  end

  # Acesso à configuração global
  def self.config
    @@config ||= Config.new
  end

  # Reset configuration (mainly for testing)
  def self.reset_config!
    @@config = nil
  end

  # Helpers principais
  def self.set_meta_tags(context : HTTP::Server::Context, **meta)
    context.meta_tags ||= Collection.new
    context.meta_tags.not_nil!.set_meta_tags(meta)
  end

  def self.set_meta_tags(context : HTTP::Server::Context, meta : Hash | NamedTuple)
    context.meta_tags ||= Collection.new
    context.meta_tags.not_nil!.set_meta_tags(meta)
  end

  # Display meta tags as HTML
  def self.display_meta_tags(context : HTTP::Server::Context)
    collection = context.meta_tags
    return default_meta_tags unless collection

    Renderer.new(collection, config).render
  end

  # Default meta tags when no collection exists
  private def self.default_meta_tags
    html = String.build do |str|
      str << %(<meta charset="utf-8">\n)
      str << %(<meta name="viewport" content="width=device-width, initial-scale=1">\n)
    end
    html
  end

  private def self.meta_tags(context : HTTP::Server::Context)
    context.meta_tags ||= Collection.new
  end
end

# Extensão do contexto do Kemal
class HTTP::Server::Context
  property meta_tags : Kemal::Meta::Collection?
end
