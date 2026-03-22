FactoryBot.define do
  factory :app do
    sequence(:name) { |n| "App #{n}" }
    tagline { "A great app tagline" }
    image_url { "https://picsum.photos/seed/test/200" }
  end
end
