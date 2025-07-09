module Kemal::Meta
  class Collection
    # Basic meta tags
    property title : String? = nil
    property description : String? = nil
    property keywords : Array(String)? = nil
    property charset : String? = "utf-8"

    # SEO directives
    property noindex : Bool | String | Array(String) = false
    property nofollow : Bool | String | Array(String) = false
    property canonical : String? = nil

    # Multi-regional support
    property alternate : Hash(String, String) = {} of String => String
    property hreflang : Hash(String, String) = {} of String => String
    property locale : String? = nil

    # Pagination
    property prev : String? = nil
    property next : String? = nil

    # Images
    property image_src : String? = nil
    property favicon : String? = nil

    # Social media
    property og : Hash(String, String | Array(String)) = {} of String => String | Array(String)
    property twitter : Hash(String, String) = {} of String => String

    # Geolocation
    property geo_location : GeoLocation? = nil
    property geo_tags : Hash(String, String) = {} of String => String

    # Schema.org structured data
    property schema : Hash(String, String | Array(String)) = {} of String => String | Array(String)

    # Custom meta tags
    property custom : Hash(String, String | Array(String)) = {} of String => String | Array(String)

    # Timestamps
    property created_at : Time? = nil
    property updated_at : Time? = nil

    def initialize
      @created_at = Time.utc
    end

    def set_meta_tags(meta : NamedTuple | Hash)
      @updated_at = Time.utc

      meta.each do |key, value|
        case key.to_s
        when "title"
          @title = value.try(&.to_s)
        when "description"
          @description = value.try(&.to_s)
        when "keywords"
          case value
          when Array
            @keywords = value.map(&.to_s)
          when String
            @keywords = [value]
          when Nil
            @keywords = nil
          else
            @keywords = [value.to_s]
          end
        when "charset"
          @charset = value.try(&.to_s)
        when "noindex"
          case value
          when Bool
            @noindex = value
          when String
            @noindex = value
          when Array
            @noindex = value.map(&.to_s)
          when Nil
            @noindex = false
          else
            @noindex = value.to_s
          end
        when "nofollow"
          case value
          when Bool
            @nofollow = value
          when String
            @nofollow = value
          when Array
            @nofollow = value.map(&.to_s)
          when Nil
            @nofollow = false
          else
            @nofollow = value.to_s
          end
        when "canonical"
          @canonical = value.try(&.to_s)
        when "alternate"
          case value
          when Hash
            @alternate = value.transform_values(&.to_s)
          when Nil
            @alternate = {} of String => String
          else
            # Handle single alternate URL
            @alternate = {"default" => value.to_s}
          end
        when "hreflang"
          case value
          when Hash
            @hreflang = value.transform_values(&.to_s)
          when Nil
            @hreflang = {} of String => String
          else
            @hreflang = {"default" => value.to_s}
          end
        when "locale"
          @locale = value.try(&.to_s)
        when "prev"
          @prev = value.try(&.to_s)
        when "next"
          @next = value.try(&.to_s)
        when "image_src"
          @image_src = value.try(&.to_s)
        when "favicon"
          @favicon = value.try(&.to_s)
        when "og"
          case value
          when Hash
            @og = value.transform_values do |v|
              case v
              when Array
                v.map(&.to_s).as(String | Array(String))
              when String
                v.as(String | Array(String))
              else
                v.to_s.as(String | Array(String))
              end
            end
          when Nil
            @og = {} of String => String | Array(String)
          else
            @og = {"title" => value.to_s.as(String | Array(String))}
          end
        when "twitter"
          case value
          when Hash
            @twitter = value.transform_values(&.to_s)
          when Nil
            @twitter = {} of String => String
          else
            @twitter = {"title" => value.to_s}
          end
        when "geo_location"
          case value
          when GeoLocation
            @geo_location = value
            @geo_tags = value.to_meta_tags
          when Hash
            @geo_location = GeoLocation.from_hash(value)
            @geo_tags = @geo_location.not_nil!.to_meta_tags
          when Nil
            @geo_location = nil
            @geo_tags = {} of String => String
          end
        when "schema"
          case value
          when Hash
            @schema = value.transform_values do |v|
              case v
              when Array
                v.map(&.to_s).as(String | Array(String))
              when String
                v.as(String | Array(String))
              else
                v.to_s.as(String | Array(String))
              end
            end
          when Nil
            @schema = {} of String => String | Array(String)
          else
            @schema = {"@type" => value.to_s.as(String | Array(String))}
          end
        else
          # Handle custom meta tags
          case value
          when Array
            @custom[key.to_s] = value.map(&.to_s).as(String | Array(String))
          when String
            @custom[key.to_s] = value.as(String | Array(String))
          when Nil
            # Skip nil values for custom tags
          else
            @custom[key.to_s] = value.to_s.as(String | Array(String))
          end
        end
      end
    end

    # Merge with another collection
    def merge!(other : Collection)
      @title = other.title if other.title
      @description = other.description if other.description
      @keywords = other.keywords if other.keywords
      @charset = other.charset if other.charset
      @noindex = other.noindex if other.noindex
      @nofollow = other.nofollow if other.nofollow
      @canonical = other.canonical if other.canonical
      @alternate.merge!(other.alternate)
      @hreflang.merge!(other.hreflang)
      @locale = other.locale if other.locale
      @prev = other.prev if other.prev
      @next = other.next if other.next
      @image_src = other.image_src if other.image_src
      @favicon = other.favicon if other.favicon
      @og.merge!(other.og)
      @twitter.merge!(other.twitter)
      @geo_location = other.geo_location if other.geo_location
      @geo_tags.merge!(other.geo_tags)
      @schema.merge!(other.schema)
      @custom.merge!(other.custom)
      @updated_at = Time.utc
    end

    # Check if collection has any meta tags
    def empty?
      @title.nil? && @description.nil? && @keywords.nil? &&
        @og.empty? && @twitter.empty? && @custom.empty? && @schema.empty?
    end

    # Get all alternate URLs including hreflang
    def all_alternates
      @alternate.merge(@hreflang)
    end

    # Get effective locale (from collection or geo location)
    def effective_locale
      @locale || @geo_location.try(&.locale)
    end

    # Validate meta tags
    def validate!
      # Title validation
      if title = @title
        raise "Title cannot be empty" if title.empty?
      end

      # URL validation for canonical
      if canonical = @canonical
        raise "Canonical URL must be absolute" unless canonical.starts_with?("http")
      end

      # Validate alternate URLs
      @alternate.each do |lang, url|
        raise "Alternate URL for '#{lang}' must be absolute" unless url.starts_with?("http")
      end

      # Validate hreflang codes
      @hreflang.each do |lang, url|
        raise "Invalid hreflang code: #{lang}" unless valid_hreflang?(lang)
        raise "Hreflang URL for '#{lang}' must be absolute" unless url.starts_with?("http")
      end
    end

    private def valid_hreflang?(lang : String)
      # Basic validation for hreflang codes (ISO 639-1 and ISO 3166-1)
      lang.match(/^[a-z]{2}(-[A-Z]{2})?$/) || lang == "x-default"
    end
  end
end
