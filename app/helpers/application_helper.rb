require 'kramdown'

module ApplicationHelper

  def render_rich_html(obj)
    Kramdown::Document.new(obj.rich).to_html
  end
end
