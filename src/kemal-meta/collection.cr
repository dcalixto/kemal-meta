require "log"

module Kemal::Meta
  class Collection
    # Logger do shard. Usado em `debug` para o rastreio de tags: fica fora do
    # stdout em produção (LOG_LEVEL=info) e, quando ligado, sai pelo pipeline
    # estruturado da aplicação — antes era um `puts` incondicional por tag, que
    # enchia o log de produção e escapava do formatter/LOG_LEVEL.
    Log = ::Log.for("kemal-meta")

    # Basic meta tags
    property title : String? = nil
    property description : String? = nil
    property keywords : Array(String)? = nil
    property charset : String = "utf-8"

    # SEO directives - CORRIGIDO: tipos mais específicos
    property noindex : Bool = false
    property nofollow : String? = nil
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

    def set_meta_tags(meta : Hash | NamedTuple)
      @updated_at = Time.utc

      # Convert NamedTuple to Hash first
      tags = case meta
             when NamedTuple
               meta.to_h
             when Hash
               meta
             else
               meta.to_h
             end

      tags.each do |key, value|
        Log.debug { "Processing key: #{key}, value: #{value.inspect}, type: #{value.class}" }

        case key.to_s
        when "title"
          @title = value.to_s if value
        when "description"
          @description = value.to_s if value
        when "keywords"
          case value
          when Array
            @keywords = value.map(&.to_s)
          when String
            @keywords = [value.to_s]
          when Nil
            @keywords = nil
          end
        when "charset"
          @charset = value.to_s if value
        when "noindex"
          @noindex = !!value
        when "nofollow"
          case value
          when Bool
            @nofollow = value ? "nofollow" : nil
          when String
            @nofollow = value
          when Nil
            @nofollow = nil
          end
        when "robots"
          @nofollow = value.to_s if value
        when "canonical"
          @canonical = value.to_s if value
        when "prev"
          @prev = value.to_s if value
        when "next"
          @next = value.to_s if value
        when "favicon"
          @favicon = value.to_s if value
        when "image_src"
          @image_src = value.to_s if value
        when "alternate"
          case value
          when Hash
            @alternate = value.transform_keys(&.to_s).transform_values(&.to_s)
          when NamedTuple
            @alternate = value.to_h.transform_keys(&.to_s).transform_values(&.to_s)
          when Nil
            @alternate = {} of String => String
          end
        when "hreflang"
          case value
          when Hash
            @hreflang = value.transform_keys(&.to_s).transform_values(&.to_s)
          when NamedTuple
            @hreflang = value.to_h.transform_keys(&.to_s).transform_values(&.to_s)
          when Nil
            @hreflang = {} of String => String
          end
        when "og", "og_title", "og_description", "og_type", "og_url", "og_image"
          # puts "🔍 Processing OG tags: #{key} = #{value.inspect}"

          # Handle individual OG properties
          og_key = case key.to_s
                   when "og_title"
                     "title"
                   when "og_description"
                     "description"
                   when "og_type"
                     "type"
                   when "og_url"
                     "url"
                   when "og_image"
                     "image"
                   when "og"
                     # Handle nested hash or NamedTuple
                     case value
                     when Hash
                       #  puts "🔍 OG value is Hash, processing..."
                       @og = value.transform_keys(&.to_s).transform_values do |v|
                         #  puts "🔍 Transforming OG value: #{v.inspect}"
                         case v
                         when Array
                           v.map(&.to_s).as(String | Array(String))
                         when String
                           v.as(String | Array(String))
                         else
                           v.to_s.as(String | Array(String))
                         end
                       end
                       #  puts "🔍 Final @og after processing: #{@og.inspect}"
                       next
                     when NamedTuple
                       #  puts "🔍 OG value is NamedTuple, converting to Hash..."
                       hash_value = value.to_h
                       @og = hash_value.transform_keys(&.to_s).transform_values do |v|
                         #  puts "🔍 Transforming OG value: #{v.inspect}"
                         case v
                         when Array
                           v.map(&.to_s).as(String | Array(String))
                         when String
                           v.as(String | Array(String))
                         else
                           v.to_s.as(String | Array(String))
                         end
                       end
                       #  puts "🔍 Final @og after processing: #{@og.inspect}"
                       next
                     when Nil
                       @og = {} of String => String | Array(String)
                       next
                     end
                     nil
                   else
                     nil
                   end

          if og_key && value
            @og[og_key] = value.to_s.as(String | Array(String))
            # puts "🔍 Set OG[#{og_key}] = #{value.to_s}"
          end
        when "twitter", "twitter_card", "twitter_title", "twitter_description", "twitter_image"
          # puts "🔍 Processing Twitter tags: #{key} = #{value.inspect}"

          # Handle individual Twitter properties
          twitter_key = case key.to_s
                        when "twitter_card"
                          "card"
                        when "twitter_title"
                          "title"
                        when "twitter_description"
                          "description"
                        when "twitter_image"
                          "image"
                        when "twitter"
                          # Handle nested hash or NamedTuple
                          case value
                          when Hash
                            # puts "🔍 Twitter value is Hash, processing..."
                            @twitter = value.transform_keys(&.to_s).transform_values(&.to_s)
                            # puts "🔍 Final @twitter after processing: #{@twitter.inspect}"
                            next
                          when NamedTuple
                            # puts "🔍 Twitter value is NamedTuple, converting to Hash..."
                            hash_value = value.to_h
                            @twitter = hash_value.transform_keys(&.to_s).transform_values(&.to_s)
                            # puts "🔍 Final @twitter after processing: #{@twitter.inspect}"
                            next
                          when Nil
                            @twitter = {} of String => String
                            next
                          end
                          nil
                        else
                          nil
                        end

          if twitter_key && value
            @twitter[twitter_key] = value.to_s
            # puts "🔍 Set Twitter[#{twitter_key}] = #{value.to_s}"
          end
        when "article"
          # Handle article meta tags
          case value
          when Hash
            value.each do |prop, val|
              case val
              when Array
                @custom["article:#{prop}"] = val.map(&.to_s)
              else
                @custom["article:#{prop}"] = val.to_s
              end
            end
          when NamedTuple
            value.to_h.each do |prop, val|
              case val
              when Array
                @custom["article:#{prop}"] = val.map(&.to_s)
              else
                @custom["article:#{prop}"] = val.to_s
              end
            end
          end
        when "schema"
          case value
          when Hash
            @schema = value.transform_keys(&.to_s).transform_values do |v|
              case v
              when Array
                v.map(&.to_s).as(String | Array(String))
              when String
                v.as(String | Array(String))
              else
                v.to_s.as(String | Array(String))
              end
            end
          when NamedTuple
            hash_value = value.to_h
            @schema = hash_value.transform_keys(&.to_s).transform_values do |v|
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
          end
        when "geo_location"
          case value
          when GeoLocation
            @geo_location = value
            update_geo_tags
          when Nil
            @geo_location = nil
            @geo_tags = {} of String => String
          end
        else
          # Custom meta tags
          case value
          when String
            @custom[key.to_s] = value
          when Array
            @custom[key.to_s] = value.map(&.to_s)
          when Nil
            @custom.delete(key.to_s)
          else
            @custom[key.to_s] = value.to_s
          end
        end
      end

      # puts "🔍 Final state - OG: #{@og.inspect}, Twitter: #{@twitter.inspect}"
    end

    # Merge with another collection
    def merge!(other : Collection)
      @title = other.title if other.title
      @description = other.description if other.description
      @keywords = other.keywords if other.keywords
      @charset = other.charset if other.charset
      @noindex = other.noindex if other.noindex != false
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
      @locale || @geo_location.try(&.locale_or_default)
    end

    # Validate meta tags
    def validate!
      # Title validation
      if title = @title
        raise "Title cannot be empty" if title.empty?
        raise "Title too long (max 60 characters)" if title.size > 60
      end

      # Description validation
      if description = @description
        raise "Description too long (max 160 characters)" if description.size > 160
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
        raise "Hreflang URL for '#{lang}' must be absolute" unless url.starts_with?("http")
        # Basic hreflang format validation
        unless lang.match(/^[a-z]{2}(-[A-Z]{2})?$/) || lang == "x-default"
          raise "Invalid hreflang code: #{lang}"
        end
      end

      # Validate OG tags
      @og.each do |property, value|
        case property
        when "url"
          if value.is_a?(String) && !value.starts_with?("http")
            raise "OG URL must be absolute"
          end
        when "image"
          if value.is_a?(String) && !value.starts_with?("http")
            raise "OG image URL must be absolute"
          end
        end
      end
    end

    # Get formatted title with site name
    def formatted_title(config : Config)
      return config.site unless @title

      if config.title_limit && @title.not_nil!.size > config.title_limit
        truncated = @title.not_nil![0...config.title_limit].strip
        "#{truncated}#{config.separator}#{config.site}"
      else
        "#{@title}#{config.separator}#{config.site}"
      end
    end

    # Get robots directive
    def robots_directive
      directives = [] of String

      # Handle noindex
      if @noindex
        directives << "noindex"
      end

      # Handle nofollow - CORRIGIDO: verificar se não é nil
      if nofollow_val = @nofollow
        directives << nofollow_val
      end

      # Return joined directives or nil if empty
      directives.empty? ? nil : directives.join(", ")
    end

    private def update_geo_tags
      if geo = @geo_location
        @geo_tags = geo.to_meta_tags
      end
    end
  end
end
