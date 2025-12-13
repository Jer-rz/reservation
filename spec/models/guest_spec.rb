require "rails_helper"

RSpec.describe Guest, type: :model do
  describe "associations" do
    it { should have_many(:guest_phone_numbers).dependent(:destroy) }
    it { should have_many(:bookings).dependent(:destroy) }
  end

  describe "validations" do
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email) }

  end
end
