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
      # Content-Type with charset
      if charset = @collection.charset
        str << %(<meta content="text/html; charset=#{escape_html(charset)}" http-equiv="Content-Type">\n)
      end

      # IE compatibility
      str << %(<meta content="IE=edge" http-equiv="X-UA-Compatible">\n)

      # Viewport
      str << %(<meta content="width=device-width,initial-scale=1" name="viewport">\n)

      # Title
      if title = build_title
        str << %(<title>#{escape_html(title)}</title>\n)
      end

      # Author
      if author = @collection.custom["author"]?
        author_content = author.is_a?(Array) ? author.join(", ") : author.to_s
        str << %(<meta content="#{escape_html(author_content)}" name="author">\n)
      end

      # Description
      if description = @collection.description
        description = apply_limit(description, @config.description_limit)
        str << %(<meta content="#{escape_html(description)}" name="description">\n)
      end

      # Keywords
      if keywords = @collection.keywords
        keywords_str = build_keywords(keywords)
        str << %(<meta content="#{escape_html(keywords_str)}" name="keywords">\n)
      end
    end

    private def render_seo_tags(str)
      # Robots directives
      robots = build_robots_directive
      if !robots.empty?
        str << %(<meta content="#{escape_html(robots)}" name="robots">\n)
      end
    end

    private def render_links(str)
      # Canonical
      if canonical = @collection.canonical
        str << %(<link href="#{escape_html(canonical)}" rel="canonical">\n)
      end

      # Alternate and hreflang
      @collection.all_alternates.each do |lang, url|
        str << %(<link href="#{escape_html(url)}" hreflang="#{escape_html(lang)}" rel="alternate">\n)
      end

      # Pagination
      if prev = @collection.prev
        str << %(<link href="#{escape_html(prev)}" rel="prev">\n)
      end

      if next_url = @collection.next
        str << %(<link href="#{escape_html(next_url)}" rel="next">\n)
      end

      # Favicon
      if favicon = @collection.favicon
        str << %(<link href="#{escape_html(favicon)}" rel="icon">\n)
      end

      # Image src
      if image_src = @collection.image_src
        str << %(<link href="#{escape_html(image_src)}" rel="image_src">\n)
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
            str << %(<meta content="#{escape_html(v)}" property="og:#{escape_html(property)}">\n)
          end
        when String
          str << %(<meta content="#{escape_html(value)}" property="og:#{escape_html(property)}">\n)
        end
      end
    end

    private def render_twitter_tags(str)
      @collection.twitter.each do |name, content|
        str << %(<meta content="#{escape_html(content)}" name="twitter:#{escape_html(name)}">\n)
      end
    end

    private def render_geo_tags(str)
      @collection.geo_tags.each do |name, content|
        str << %(<meta content="#{escape_html(content)}" name="#{escape_html(name)}">\n)
      end
    end

    private def render_schema_tags(str)
      @collection.schema.each do |property, value|
        case value
        when Array(String)
          value.each do |v|
            str << %(<meta content="#{escape_html(v)}" itemprop="#{escape_html(property)}">\n)
          end
        when String
          str << %(<meta content="#{escape_html(value)}" itemprop="#{escape_html(property)}">\n)
        end
      end
    end

    private def render_custom_tags(str)
      @collection.custom.each do |name, value|
        # Skip author as it's handled in basic tags
        next if name == "author"

        case value
        when Array(String)
          content = value.join(", ")
          str << %(<meta content="#{escape_html(content)}" name="#{escape_html(name)}">\n)
        when String
          str << %(<meta content="#{escape_html(value)}" name="#{escape_html(name)}">\n)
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

      # Add default robots directives if none specified
      if directives.empty?
        directives = ["index", "follow", "max-snippet:-1", "max-image-preview:large", "max-video-preview:-1"]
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
