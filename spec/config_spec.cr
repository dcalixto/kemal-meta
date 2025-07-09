require "./spec_helper"

describe Kemal::Meta::Config do
  describe "#initialize" do
    it "sets default values" do
      config = Kemal::Meta::Config.new
      
      config.separator.should eq(" | ")
      config.reverse.should be_false
      config.title_limit.should eq(70)
      config.description_limit.should eq(300)
      config.keywords_limit.should eq(255)
      config.keywords_separator.should eq(", ")
      config.keywords_lowercase.should be_true
      config.default_locale.should eq("en-US")
      config.supported_locales.should eq(["en-US"])
      config.auto_locale_detection.should be_false
      config.auto_geo_location.should be_false
      config.cache_enabled.should be_false
      config.cache_ttl.should eq(3600)
    end
  end

  describe "#validate!" do
    it "passes validation with default values" do
      config = Kemal::Meta::Config.new
      expect_raises(Exception, "default_locale must be in supported_locales") do
        config.default_locale = "pt-BR"
        config.validate!
      end
    end

    it "validates title_limit is positive" do
      config = Kemal::Meta::Config.new
      config.title_limit = -1
      expect_raises(Exception, "title_limit must be positive") do
        config.validate!
      end
    end

    it "validates description_limit is positive" do
      config = Kemal::Meta::Config.new
      config.description_limit = 0
      expect_raises(Exception, "description_limit must be positive") do
        config.validate!
      end
    end

    it "validates keywords_limit is positive" do
      config = Kemal::Meta::Config.new
      config.keywords_limit = -5
      expect_raises(Exception, "keywords_limit must be positive") do
        config.validate!
      end
    end

    it "validates default_locale is in supported_locales" do
      config = Kemal::Meta::Config.new
      config.default_locale = "pt-BR"
      config.supported_locales = ["en-US", "es-ES"]
      expect_raises(Exception, "default_locale must be in supported_locales") do
        config.validate!
      end
    end

    it "validates site name is not empty when set" do
      config = Kemal::Meta::Config.new
      config.site = ""
      expect_raises(Exception, "site name cannot be empty") do
        config.validate!
      end
    end
  end

  describe "#locale_detection_priority" do
    it "maps symbols to proper values" do
      config = Kemal::Meta::Config.new
      config.locale_detection_sources = [:header, :geo, :url, :cookie]
      
      priority = config.locale_detection_priority
      priority.should eq([:accept_language_header, :geo_location, :url_parameter, :locale_cookie])
    end

    it "keeps unknown symbols as is" do
      config = Kemal::Meta::Config.new
      config.locale_detection_sources = [:custom, :other]
      
      priority = config.locale_detection_priority
      priority.should eq([:custom, :other])
    end
  end
end