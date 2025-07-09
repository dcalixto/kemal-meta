module Kemal::Meta
  class Config
    # Site configuration
    property site : String? = nil
    property separator : String = " | "
    property reverse : Bool = false

    # Limits
    property title_limit : Int32? = 70
    property description_limit : Int32? = 300
    property keywords_limit : Int32? = 255

    # Keywords settings
    property keywords_separator : String = ", "
    property keywords_lowercase : Bool = true

    # Global meta tags
    property open_graph : Hash(String, String | Array(String)) = {} of String => String | Array(String)
    property twitter : Hash(String, String) = {} of String => String
    property schema : Hash(String, String | Array(String)) = {} of String => String | Array(String)

    # Geolocation settings
    property auto_geo_location : Bool = false
    property geo_api_key : String? = nil
    property geo_api_provider : String = "ipgeolocation" # "ipgeolocation", "maxmind", "ipapi"

    # Localization settings
    property default_locale : String = "en-US"
    property supported_locales : Array(String) = ["en-US"]
    property auto_locale_detection : Bool = false
    property locale_detection_sources : Array(Symbol) = [:header, :geo, :url, :cookie]

    # Cache settings
    property cache_enabled : Bool = false
    property cache_ttl : Int32 = 3600 # 1 hour

    # Property tags to render
    property property_tags : Array(String) = ["og", "twitter", "article", "fb", "geo"]

    # Default values
    property default_description : String? = nil
    property default_keywords : Array(String) = [] of String
    property default_image : String? = nil

    # Validation
    def validate!
      raise "site name cannot be empty" if site.try(&.empty?)
      raise "title_limit must be positive" if title_limit.try(&.< 1)
      raise "description_limit must be positive" if description_limit.try(&.< 1)
      raise "keywords_limit must be positive" if keywords_limit.try(&.< 1)
      raise "default_locale must be in supported_locales" unless supported_locales.includes?(default_locale)
    end

    # Locale detection priority
    def locale_detection_priority
      locale_detection_sources.map do |source|
        case source
        when :header then :accept_language_header
        when :geo    then :geo_location
        when :url    then :url_parameter
        when :cookie then :locale_cookie
        else              source
        end
      end
    end
  end
end
