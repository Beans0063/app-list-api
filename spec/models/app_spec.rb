require 'rails_helper'

RSpec.describe App, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:tagline) }
    it { is_expected.to validate_presence_of(:image_url) }
  end

  describe ".search" do
    let!(:picnic) { create(:app, name: "Picnic Basket", tagline: "Fill up your basket") }
    let!(:sandwich) { create(:app, name: "Sandwich Builder", tagline: "Design the tastiest sandwiches") }

    it "matches on name" do
      expect(App.search("Picnic")).to contain_exactly(picnic)
    end

    it "matches on tagline" do
      expect(App.search("tastiest")).to contain_exactly(sandwich)
    end

    it "is case-insensitive" do
      expect(App.search("picnic")).to contain_exactly(picnic)
    end

    it "returns multiple matches" do
      expect(App.search("B")).to contain_exactly(picnic, sandwich)
    end

    it "returns nothing when there are no matches" do
      expect(App.search("xyz_no_match")).to be_empty
    end

    it "safely handles SQL LIKE wildcards in search input" do
      expect(App.search("%")).to be_empty
    end
  end
end
