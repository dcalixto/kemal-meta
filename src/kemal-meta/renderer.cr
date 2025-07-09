module Kemal::Meta
  class Renderer
    def initialize(@collection : Collection, @config : Config)
    end

    def render
      html = String.build do |str|
        render_basic_tags(str)
        render_seo_tags(str)
        render_og_tags(str)
        render_twitter_tags(str)
        render_geo_tags(str)
        render_schema_tags(str)
        render_custom_tags(str)
      end

      html
    end

    private def render_basic_tags(str)
      # Charset
      if charset = @collection.charset
        str << %(<meta charset="#{escape_html(charset)}">\n)
      end

      # Viewport
      str << %(<meta name="viewport" content="width=device-width, initial-scale=1.0">\n)

      # Title
      if title = build_title
        str << %(<title>#{escape_html(title)}</title>\n)
      end

      # Description
      if description = build_description
        str << %(<meta name="description" content="#{escape_html(description)}">\n)
      end

      # Keywords
      if keywords = build_keywords
        str << %(<meta name="keywords" content="#{escape_html(keywords)}">\n)
      end

      # Favicon
      if favicon = @collection.favicon
        str << %(<link rel="icon" href="#{escape_html(favicon)}">\n)
      end

      # Image src
      if image_src = @collection.image_src
        str << %(<link rel="image_src" href="#{escape_html(image_src)}">\n)
      end
    end

    private def render_seo_tags(str)
      # Robots directives
      robots = build_robots_directive
      unless robots.empty?
        str << %(<meta name="robots" content="#{robots}">\n)
      end

      # Canonical URL
      if canonical = @collection.canonical
        str << %(<link rel="canonical" href="#{escape_html(canonical)}">\n)
      end

      # Alternate URLs
      @collection.alternate.each do |lang, url|
        str << %(<link rel="alternate" hreflang="#{escape_html(lang)}" href="#{escape_html(url)}">\n)
      end

      # Hreflang URLs
      @collection.hreflang.each do |lang, url|
        str << %(<link rel="alternate" hreflang="#{escape_html(lang)}" href="#{escape_html(url)}">\n)
      end

      # Pagination
      if prev = @collection.prev
        str << %(<link rel="prev" href="#{escape_html(prev)}">\n)
      end

      if next_url = @collection.next
        str << %(<link rel="next" href="#{escape_html(next_url)}">\n)
      end
    end

    private def render_og_tags(str)
      return if @collection.og.empty?

      @collection.og.each do |property, content|
        case content
        when Array(String)
          content.each do |value|
            str << %(<meta property="og:#{escape_html(property)}" content="#{escape_html(value)}">\n)
          end
        when String
          str << %(<meta property="og:#{escape_html(property)}" content="#{escape_html(content)}">\n)
        end
      end

      # Add site name from config if not present
      unless @collection.og.has_key?("site_name")
        if site = @config.site
          str << %(<meta property="og:site_name" content="#{escape_html(site)}">\n)
        end
      end

      # Add locale if not present
      unless @collection.og.has_key?("locale")
        if locale = @collection.locale || @config.default_locale
          str << %(<meta property="og:locale" content="#{escape_html(locale)}">\n)
        end
      end
    end

    private def render_twitter_tags(str)
      return if @collection.twitter.empty?

      @collection.twitter.each do |name, content|
        str << %(<meta name="twitter:#{escape_html(name)}" content="#{escape_html(content)}">\n)
      end
    end

    private def render_geo_tags(str)
      return if @collection.geo_tags.empty?

      @collection.geo_tags.each do |name, content|
        str << %(<meta name="#{escape_html(name)}" content="#{escape_html(content)}">\n)
      end
    end

    private def render_schema_tags(str)
      str << render_schema(@collection.schema)
    end

    private def render_custom_tags(str)
      str << render_custom(@collection.custom)
    end

    private def render_schema(schema : Hash(String, String | Array(String))) : String
      return "" if schema.empty?

      # Render as microdata meta tags with itemprop
      schema.map do |property, content|
        case content
        when Array(String)
          content.map do |value|
            %(<meta itemprop="#{escape_html(property)}" content="#{escape_html(value)}">)
          end.join("\n")
        when String
          %(<meta itemprop="#{escape_html(property)}" content="#{escape_html(content)}">)
        end
      end.join("\n")
    end

    private def render_custom(custom : Hash(String, String | Array(String))) : String
      custom.map do |name, content|
        case content
        when Array(String)
          %(<meta name="#{name}" content="#{escape_html(content.join(", "))}">)
        else
          %(<meta name="#{name}" content="#{escape_html(content.to_s)}">)
        end
      end.join("\n")
    end

    private def build_title
      title = @collection.title
      return nil unless title

      # Apply title limit if configured
      if limit = @config.title_limit
        title = apply_title_limit(title, limit)
      end

      # Add site name if configured
      if site = @config.site
        if @config.reverse
          "#{site}#{@config.separator}#{title}"
        else
          "#{title}#{@config.separator}#{site}"
        end
      else
        title
      end
    end

    private def build_description
      description = @collection.description || @config.default_description
      return nil unless description

      # Apply description limit if configured
      if limit = @config.description_limit
        description = description[0, limit] if description.size > limit
      end

      description
    end

    private def build_keywords
      keywords = @collection.keywords || @config.default_keywords
      return nil if keywords.nil? || keywords.empty?

      # Process keywords
      processed_keywords = keywords.dup
      processed_keywords = processed_keywords.map(&.downcase) if @config.keywords_lowercase

      # Apply keywords limit if configured
      if limit = @config.keywords_limit
        apply_keywords_limit(processed_keywords, limit)
      else
        processed_keywords.join(@config.keywords_separator)
      end
    end

    private def build_robots_directive
      directives = [] of String

      case @collection.noindex
      when true
        directives << "noindex"
      when String
        directives << @collection.noindex.as(String)
      when Array(String)
        directives.concat(@collection.noindex.as(Array(String)))
      end

      case @collection.nofollow
      when true
        directives << "nofollow"
      when String
        directives << @collection.nofollow.as(String)
      when Array(String)
        directives.concat(@collection.nofollow.as(Array(String)))
      end

      directives.join(", ")
    end

    private def escape_html(text : String)
      text.gsub("&", "&amp;")
        .gsub("<", "&lt;")
        .gsub(">", "&gt;")
        .gsub("\"", "&quot;")
        .gsub("'", "&#39;")
    end

    private def apply_title_limit(title : String, limit : Int32) : String
      return title if title.size <= limit
      title[0...limit].rstrip
    end

    private def apply_keywords_limit(keywords : Array(String), limit : Int32) : String
      joined = keywords.join(@config.keywords_separator)
      return joined if joined.size <= limit

      # Trim to fit within limit
      result = ""
      keywords.each do |keyword|
        test_result = result.empty? ? keyword : "#{result}#{@config.keywords_separator}#{keyword}"
        if test_result.size <= limit
          result = test_result
        else
          break
        end
      end

      # If result is still too long, truncate the last keyword
      if result.size > limit
        result = result[0, limit].rstrip.chomp(@config.keywords_separator.rstrip)
      end

      result
    end
  end
end
