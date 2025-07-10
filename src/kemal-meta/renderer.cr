module Kemal::Meta
  class Renderer
    def initialize(@collection : Collection, @config : Config)
    end

    def render
      html = String.build do |str|
        render_basic_tags(str)
        render_seo_tags(str)
        render_links(str)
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
      if description = @collection.description
        description = apply_limit(description, @config.description_limit)
        str << %(<meta name="description" content="#{escape_html(description)}">\n)
      end

      # Keywords
      if keywords = @collection.keywords
        keywords_str = build_keywords(keywords)
        str << %(<meta name="keywords" content="#{escape_html(keywords_str)}">\n)
      end
    end

    private def render_seo_tags(str)
      # Robots directives
      robots = build_robots_directive
      if !robots.empty?
        str << %(<meta name="robots" content="#{escape_html(robots)}">\n)
      end
    end

    private def render_links(str)
      # Canonical
      if canonical = @collection.canonical
        str << %(<link rel="canonical" href="#{escape_html(canonical)}">\n)
      end

      # Alternate and hreflang
      @collection.all_alternates.each do |lang, url|
        str << %(<link rel="alternate" hreflang="#{escape_html(lang)}" href="#{escape_html(url)}">\n)
      end

      # Pagination
      if prev = @collection.prev
        str << %(<link rel="prev" href="#{escape_html(prev)}">\n)
      end

      if next_url = @collection.next
        str << %(<link rel="next" href="#{escape_html(next_url)}">\n)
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

    private def render_og_tags(str)
      # Add site_name from config if not already present
      og_tags = @collection.og.dup
      if @config.site && !og_tags.has_key?("site_name")
        og_tags["site_name"] = @config.site.not_nil!
      end

      og_tags.each do |property, value|
        case value
        when Array(String)
          value.each do |v|
            str << %(<meta property="og:#{escape_html(property)}" content="#{escape_html(v)}">\n)
          end
        when String
          str << %(<meta property="og:#{escape_html(property)}" content="#{escape_html(value)}">\n)
        end
      end
    end

    private def render_twitter_tags(str)
      @collection.twitter.each do |name, content|
        str << %(<meta name="twitter:#{escape_html(name)}" content="#{escape_html(content)}">\n)
      end
    end

    private def render_geo_tags(str)
      @collection.geo_tags.each do |name, content|
        str << %(<meta name="#{escape_html(name)}" content="#{escape_html(content)}">\n)
      end
    end

    private def render_schema_tags(str)
      @collection.schema.each do |property, value|
        case value
        when Array(String)
          value.each do |v|
            str << %(<meta itemprop="#{escape_html(property)}" content="#{escape_html(v)}">\n)
          end
        when String
          str << %(<meta itemprop="#{escape_html(property)}" content="#{escape_html(value)}">\n)
        end
      end
    end

    private def render_custom_tags(str)
      @collection.custom.each do |name, value|
        case value
        when Array(String)
          content = value.join(", ")
          str << %(<meta name="#{escape_html(name)}" content="#{escape_html(content)}">\n)
        when String
          str << %(<meta name="#{escape_html(name)}" content="#{escape_html(value)}">\n)
        end
      end
    end

    private def build_title
      title = @collection.title
      return nil unless title

      # Apply title limit first
      title = apply_limit(title, @config.title_limit) if @config.title_limit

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

    private def build_keywords(keywords)
      # Apply keywords limit
      keywords_str = keywords.join(@config.keywords_separator)
      keywords_str = apply_limit(keywords_str, @config.keywords_limit) if @config.keywords_limit

      # Apply lowercase if configured
      keywords_str = keywords_str.downcase if @config.keywords_lowercase

      keywords_str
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

    private def apply_limit(text : String, limit : Int32?)
      return text unless limit
      return text if text.size <= limit
      text[0...limit]
    end

    private def escape_html(text : String)
      text.gsub("&", "&amp;")
        .gsub("<", "&lt;")
        .gsub(">", "&gt;")
        .gsub("\"", "&quot;")
        .gsub("'", "&#39;")
    end
  end
end
