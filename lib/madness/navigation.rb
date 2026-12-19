module Madness
  # Handle the navigation links for a given directory
  class Navigation
    include ServerHelper

    using ArrayRefinements
    using StringRefinements

    attr_reader :dir

    def initialize(dir)
      @dir = dir
    end

    def links
      @links ||= if tree?
        tree
        @current_links || []
      else
        sorted_links(directory.list)
      end
    end

    def tree?
      config.nav_tree
    end

    def tree
      @tree ||= build_tree(root_directory.tree, docroot)
    end

    def current_path
      dir
    end

    def caption
      @caption ||= (dir == docroot ? 'Index' : File.basename(dir).to_label)
    end

    def with_search?
      true
    end

  private

    def directory
      @directory ||= Directory.new(dir)
    end

    def root_directory
      @root_directory ||= Directory.new(docroot)
    end

    def sorted_links(items)
      config.sort_order == 'mixed' ? items.nat_sort(by: :href) : items
    end

    def build_tree(items, path)
      sorted = sorted_links(items)
      @current_links = sorted if path == dir
      sorted.each do |item|
        item.children = build_tree(item.children, item.path) if item.dir?
      end
      sorted
    end

    def config
      Settings.instance
    end
  end
end
