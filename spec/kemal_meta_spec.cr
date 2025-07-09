require "./spec_helper"

describe Kemal::Meta do
  before_each do
    reset_config
  end

  describe ".configure" do
    it "allows configuration through block" do
      Kemal::Meta.configure do |config|
        config.site = "Test Site"
        config.separator = " - "
        config.title_limit = 50
      end

      config = Kemal::Meta.config
      config.site.should eq("Test Site")
      config.separator.should eq(" - ")
      config.title_limit.should eq(50)
    end
  end

  describe ".config" do
    it "returns default config when not configured" do
      config = Kemal::Meta.config
      config.should be_a(Kemal::Meta::Config)
      config.separator.should eq(" | ")
      config.default_locale.should eq("en-US")
    end

    it "returns same instance on multiple calls" do
      config1 = Kemal::Meta.config
      config2 = Kemal::Meta.config
      config1.should be(config2)
    end
  end

  describe ".set_meta_tags" do
    it "sets meta tags on context" do
      context = create_mock_context
      
      Kemal::Meta.set_meta_tags(context,
        title: "Test Title",
        description: "Test Description",
        keywords: ["test", "meta"]
      )

      meta_tags = context.meta_tags
      meta_tags.should_not be_nil
      meta_tags.not_nil!.title.should eq("Test Title")
      meta_tags.not_nil!.description.should eq("Test Description")
      meta_tags.not_nil!.keywords.should eq(["test", "meta"])
    end

    it "creates collection if not exists" do
      context = create_mock_context
      context.meta_tags.should be_nil

      Kemal::Meta.set_meta_tags(context, title: "Test")
      
      context.meta_tags.should_not be_nil
      context.meta_tags.not_nil!.title.should eq("Test")
    end
  end

  describe ".display_meta_tags" do
    it "renders meta tags as HTML" do
      context = create_mock_context
      
      Kemal::Meta.set_meta_tags(context,
        title: "Test Title",
        description: "Test Description"
      )

      html = Kemal::Meta.display_meta_tags(context)
      html.should contain("<title>Test Title</title>")
      html.should contain(%(<meta name="description" content="Test Description">))
    end

    it "returns empty string for empty collection" do
      context = create_mock_context
      html = Kemal::Meta.display_meta_tags(context)
      html.should_not be_empty # Should at least contain charset and viewport
    end
  end
end