class BookingsController < ApplicationController
  rescue_from StandardError, with: :render_generic_error

  def create
    normalized = ReservationParamsNormalizer.new(params).call

    guest = create_guest(normalized[:guest])
    create_guest_phone_numbers(guest, normalized[:guest][:phones])

    reservation = create_reservation(normalized, guest)

    render json: { reservation: reservation }, status: :created
  end

  # ============================================================
  # CREATE METHODS
  # ============================================================

  def create_guest(g)
    raise ArgumentError, "Guest is required" if g.blank?
    raise ArgumentError, "Guest email is required" if g[:email].blank?

    guest =
      if g[:id].present?
        Guest.find_or_initialize_by(id: g[:id])
      else
        Guest.find_or_initialize_by(email: g[:email])
      end

    guest.assign_attributes(
      first_name: g[:first_name],
      last_name:  g[:last_name],
      email:      g[:email]
    )

    guest.save!
    guest
  rescue ActiveRecord::RecordInvalid => e
    raise e.record.errors.full_messages.join(", ")
  end

  def create_guest_phone_numbers(guest, phones)
    raise ArgumentError, "Guest is required before creating phone numbers" if guest.blank?

    Array(phones).each do |num|
      next if num.blank?
      guest.guest_phone_numbers.find_or_create_by!(number: num)
    end
  rescue ActiveRecord::RecordInvalid => e
    raise e.message
  end

  def create_reservation(data, guest)
    raise ArgumentError, "Guest is required to create reservation" if guest.blank?

    booking = Booking.new(
      guest:          guest,
      start_date:     data[:start_date],
      end_date:       data[:end_date],
      nights:         data[:nights],
      guests:         data[:guests],
      adults:         data[:adults],
      children:       data[:children],
      infants:        data[:infants],
      status:         data[:status],
      currency:       data[:currency],
      payout_price:   data[:payout_price],
      security_price: data[:security_price],
      total_price:    data[:total_price]
    )

    booking.save!
    booking
  rescue ActiveRecord::RecordInvalid => e
    raise e.record.errors.full_messages.join(", ")
  end

  # ============================================================
  # ERROR HANDLER
  # ============================================================

  def render_generic_error(e)
    render json: { errors: { base: [e.message] } },
           status: :unprocessable_entity
  end
end
