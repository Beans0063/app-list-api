class AppSerializer < Blueprinter::Base
  identifier :id

  fields :name, :tagline, :image_url
end
