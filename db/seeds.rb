# Seeds are idempotent — safe to run multiple times.
# In production, image_url would point to a CDN-backed asset store (e.g. S3 + CloudFront).
# picsum.photos is used here as a placeholder.

apps = [
  { name: "Picnic Basket", tagline: "The best way to fill up your picnic basket!", image_url: "https://picsum.photos/seed/picnic-basket/200" },
  { name: "Checkered Blanket", tagline: "Get connected with picnics near you", image_url: "https://picsum.photos/seed/checkered-blanket/200" },
  { name: "Sandwich Builder", tagline: "Design the tastiest sandwiches", image_url: "https://picsum.photos/seed/sandwich-builder/200" },
  { name: "Trail Mix Tracker", tagline: "Log and discover the best trail mixes", image_url: "https://picsum.photos/seed/trail-mix/200" },
  { name: "Lemonade Stand", tagline: "Run your own virtual lemonade business", image_url: "https://picsum.photos/seed/lemonade/200" },
  { name: "Frisbee Finder", tagline: "Locate pickup frisbee games near you", image_url: "https://picsum.photos/seed/frisbee/200" },
  { name: "Sunscreen Reminder", tagline: "Never forget to apply sunscreen again", image_url: "https://picsum.photos/seed/sunscreen/200" },
  { name: "Ant Watch", tagline: "Identify and track ant species at your picnic", image_url: "https://picsum.photos/seed/ant-watch/200" }
]

apps.each do |attrs|
  App.find_or_create_by!(name: attrs[:name]) do |app|
    app.tagline = attrs[:tagline]
    app.image_url = attrs[:image_url]
  end
end

puts "Seeded #{App.count} apps"
