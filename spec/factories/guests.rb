# spec/factories/guests.rb
FactoryBot.define do
  factory :guest do
    first_name { Faker::Name.first_name }
    last_name  { Faker::Name.last_name }
    sequence(:email) { |n| Faker::Internet.unique.email(name: "guest#{n}") }

    after(:create) do |guest|
      create_list(:guest_phone_number, 1, guest: guest)
    end
  end
end
