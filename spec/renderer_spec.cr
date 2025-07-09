require "./spec_helper"

describe Kemal::Meta::Renderer do
  describe "#render" do
    it "renders basic meta tags" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        title: "Test Title",
        description: "Test Description",
        keywords: ["test", "meta"],
        charset: "utf-8"
      })

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta charset="utf-8">))
      html.should contain(%(<meta name="viewport" content="width=device-width, initial-scale=1.0">))
      html.should contain(%(<title>Test Title</title>))
      html.should contain(%(<meta name="description" content="Test Description">))
      html.should contain(%(<meta name="keywords" content="test, meta">))
    end

    it "renders title with site name" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({title: "Page Title"})

      config = Kemal::Meta::Config.new
      config.site = "My Site"
      config.separator = " - "

      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<title>Page Title - My Site</title>))
    end

    it "renders title with site name in reverse order" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({title: "Page Title"})

      config = Kemal::Meta::Config.new
      config.site = "My Site"
      config.separator = " - "
      config.reverse = true

      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<title>My Site - Page Title</title>))
    end

    it "applies title limit" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({title: "This is a very long title that should be truncated"})

      config = Kemal::Meta::Config.new
      config.title_limit = 20

      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<title>This is a very long</title>))
    end

    it "applies description limit" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({description: "This is a very long description that should be truncated"})

      config = Kemal::Meta::Config.new
      config.description_limit = 30

      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta name="description" content="This is a very long descriptio">))
    end

    it "applies keywords limit" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({keywords: ["very", "long", "list", "of", "keywords", "that", "should", "be", "truncated"]})

      config = Kemal::Meta::Config.new
      config.keywords_limit = 20

      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta name="keywords" content="very, long, list, of">))
    end

    it "renders SEO tags" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        noindex: true,
        nofollow: true,
        canonical: "https://example.com/page"
      })

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta name="robots" content="noindex, nofollow">))
      html.should contain(%(<link rel="canonical" href="https://example.com/page">))
    end

    it "renders robots directive with string values" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        noindex: "noindex",
        nofollow: "nofollow"
      })

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta name="robots" content="noindex, nofollow">))
    end

    it "renders robots directive with array values" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        noindex: ["noindex", "noarchive"],
        nofollow: ["nofollow", "nosnippet"]
      })

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta name="robots" content="noindex, noarchive, nofollow, nosnippet">))
    end

    it "renders alternate and hreflang URLs" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        alternate: {"en" => "https://example.com/en"},
        hreflang: {"pt-BR" => "https://example.com/br"}
      })

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<link rel="alternate" hreflang="en" href="https://example.com/en">))
      html.should contain(%(<link rel="alternate" hreflang="pt-BR" href="https://example.com/br">))
    end

    it "renders pagination links" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        prev: "https://example.com/page/1",
        next: "https://example.com/page/3"
      })

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<link rel="prev" href="https://example.com/page/1">))
      html.should contain(%(<link rel="next" href="https://example.com/page/3">))
    end

    it "renders OpenGraph tags" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        og: {
          "title" => "OG Title",
          "type" => "website",
          "image" => "https://example.com/image.jpg"
        }
      })

      config = Kemal::Meta::Config.new
      config.site = "My Site"

      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta property="og:title" content="OG Title">))
      html.should contain(%(<meta property="og:type" content="website">))
      html.should contain(%(<meta property="og:image" content="https://example.com/image.jpg">))
      html.should contain(%(<meta property="og:site_name" content="My Site">))
    end

    it "renders Twitter Card tags" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        twitter: {
          "card" => "summary",
          "title" => "Twitter Title",
          "description" => "Twitter Description"
        }
      })

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta name="twitter:card" content="summary">))
      html.should contain(%(<meta name="twitter:title" content="Twitter Title">))
      html.should contain(%(<meta name="twitter:description" content="Twitter Description">))
    end

    it "renders geo location tags" do
      geo = Kemal::Meta::GeoLocation.new(
        country: "BR",
        region: "SP",
        city: "São Paulo",
        latitude: -23.5505,
        longitude: -46.6333
      )

      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({geo_location: geo})

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta name="geo.country" content="BR">))
      html.should contain(%(<meta name="geo.region" content="SP">))
      html.should contain(%(<meta name="geo.placename" content="São Paulo">))
      html.should contain(%(<meta name="geo.position" content="-23.5505;-46.6333">))
      html.should contain(%(<meta name="ICBM" content="-23.5505, -46.6333">))
    end

    it "renders schema.org structured data" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        schema: {
          "@type" => "Article",
          "headline" => "Article Title"
        }
      })

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta itemprop="@type" content="Article">))
      html.should contain(%(<meta itemprop="headline" content="Article Title">))
    end

    it "renders custom meta tags" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        "custom-tag" => "custom-value",
        "another-tag" => ["value1", "value2"]
      })

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta name="custom-tag" content="custom-value">))
      html.should contain(%(<meta name="another-tag" content="value1, value2">))
    end

    it "renders favicon and image_src" do
      collection = Kemal::Meta::Collection.new
      collection.set_meta_tags({
        favicon: "/favicon.ico",
        image_src: "https://example.com/image.jpg"
      })

      config = Kemal::Meta::Config.new
      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<link rel="icon" href="/favicon.ico">))
      html.should contain(%(<link rel="image_src" href="https://example.com/image.jpg">))
    end

    it "handles empty collection" do
      collection = Kemal::Meta::Collection.new
      config = Kemal::Meta::Config.new

      renderer = Kemal::Meta::Renderer.new(collection, config)
      html = renderer.render

      html.should contain(%(<meta charset="utf-8">))
      html.should contain(%(<meta name="viewport" content="width=device-width, initial-scale=1.0">))
    end
  end
end

module Kemal::Meta
  class GeoLocation
    property country : String?
    property region : String?
    property city : String?
    property latitude : Float64?
    property longitude : Float64?
    property timezone : String?
    property locale : String?

    def initialize(@country = nil, @region = nil, @city = nil,
                   @latitude = nil, @longitude = nil, @timezone = nil, @locale = nil)
    end

    # Detecta localização pelo IP
    def self.from_ip(ip : String)
      # Implementação para detectar localização
      # Pode usar APIs como IPGeolocation, MaxMind, etc.
      new
    end

    # Detecta localização pelo contexto da requisição
    def self.from_context(context : HTTP::Server::Context)
      ip = context.request.headers["X-Forwarded-For"]? ||
           context.request.headers["X-Real-IP"]? ||
           extract_ip_address(context.request.remote_address)

      return new unless ip
      from_ip(ip)
    end

    # Create from hash (used in Collection)
    def self.from_hash(hash : Hash)
      new(
        country: hash["country"]?.try(&.to_s),
        region: hash["region"]?.try(&.to_s),
        city: hash["city"]?.try(&.to_s),
        latitude: hash["latitude"]?.try(&.to_f64),
        longitude: hash["longitude"]?.try(&.to_f64),
        timezone: hash["timezone"]?.try(&.to_s),
        locale: hash["locale"]?.try(&.to_s)
      )
    end

    def to_meta_tags
      tags = {} of String => String

      if country_val = country
        tags["geo.country"] = country_val
      end
      
      if region_val = region
        tags["geo.region"] = region_val
      end
      
      if city_val = city
        tags["geo.placename"] = city_val
      end
      
      if lat = latitude
        if lng = longitude
          tags["geo.position"] = "#{lat};#{lng}"
          tags["ICBM"] = "#{lat}, #{lng}"
        end
      end

      tags
    end

    # Get locale based on country code
    def locale
      @locale || locale_from_country
    end

    private def locale_from_country
      case country
      when "BR" then "pt-BR"
      when "US" then "en-US"
      when "ES" then "es-ES"
      when "FR" then "fr-FR"
      when "DE" then "de-DE"
      when "IT" then "it-IT"
      when "JP" then "ja-JP"
      when "CN" then "zh-CN"
      when "RU" then "ru-RU"
      else "en-US"
      end
    end
  end
end