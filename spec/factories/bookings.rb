# spec/factories/bookings.rb
FactoryBot.define do
  factory :booking do
    association :guest
    start_date { Date.today + 1 }
    end_date   { Date.today + 5 }
    nights     { 4 }
    guests     { 2 }
    adults     { 2 }
    children   { 0 }
    infants    { 0 }
    status     { "accepted" }
    currency   { "USD" }
    payout_price   { "100.00" }
    security_price { "50.00" }
    total_price    { "150.00" }
  end
end
