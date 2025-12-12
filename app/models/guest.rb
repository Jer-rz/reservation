class Guest < ApplicationRecord
   has_many :guest_phone_numbers, dependent: :destroy
   has_many :bookings, dependent: :destroy
end
