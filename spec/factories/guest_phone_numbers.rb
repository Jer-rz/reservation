# spec/factories/guest_phone_numbers.rb
FactoryBot.define do
  factory :guest_phone_number do
    association :guest
    number { Faker::PhoneNumber.cell_phone_in_e164 } # "+639..." format
  end
end
