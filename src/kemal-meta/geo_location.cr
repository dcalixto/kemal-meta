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
           context.request.remote_address.try(&.address)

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

    # Get locale with fallback based on country code
    def locale_or_default
      @locale || locale_from_country
    end

    # Alias for compatibility
    def locale
      @locale
    end

    private def locale_from_country
      return "en-US" unless country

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
      else           "en-US"
      end
    end
  end
end