class BookingsController < ApplicationController
  rescue_from ArgumentError, with: :render_argument_error
  rescue_from ActiveRecord::RecordInvalid, with: :render_validation_error
  rescue_from StandardError, with: :render_generic_error

  def create
    normalized = normalize_params(params)

    guest = create_guest(normalized[:guest])
    create_guest_phone_numbers(guest, normalized[:guest][:phones])
    reservation = create_reservation(normalized, guest)

    render json: { reservation: reservation }, status: :created
  end

  # ============================================================
  # NORMALIZATION
  # ============================================================

  def normalize_params(p)
    {
      start_date:     p[:start_date] || p.dig(:reservation, :start_date),
      end_date:       p[:end_date]   || p.dig(:reservation, :end_date),
      nights:         p[:nights]     || p.dig(:reservation, :nights),

      guests:         p[:guests] || p.dig(:reservation, :number_of_guests),

      adults:   p[:adults]   || p.dig(:reservation, :guest_details, :number_of_adults),
      children: p[:children] || p.dig(:reservation, :guest_details, :number_of_children),
      infants:  p[:infants]  || p.dig(:reservation, :guest_details, :number_of_infants),

      status: p[:status] || p.dig(:reservation, :status_type),

      currency:       p[:currency]                       || p.dig(:reservation, :host_currency),
      payout_price:   p[:payout_price]                   || p.dig(:reservation, :expected_payout_amount),
      security_price: p[:security_price]                 || p.dig(:reservation, :listing_security_price_accurate),
      total_price:    p[:total_price]                    || p.dig(:reservation, :total_paid_amount_accurate),

      guest: normalize_guest_params(p)
    }
  end

  def normalize_guest_params(p)
    {
      id:         p.dig(:guest, :id)         || p.dig(:reservation, :guest_id),
      first_name: p.dig(:guest, :first_name) || p.dig(:reservation, :guest_first_name),
      last_name:  p.dig(:guest, :last_name)  || p.dig(:reservation, :guest_last_name),
      email:      p.dig(:guest, :email)      || p.dig(:reservation, :guest_email),

      phones: (
        [p.dig(:guest, :phone)].compact.presence ||
        Array(p.dig(:reservation, :guest_phone_numbers)).compact ||
        Array(p[:guest_phone_numbers]).compact
      )
    }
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
  end

  def create_guest_phone_numbers(guest, phones)
    raise ArgumentError, "Guest is required before creating phone numbers" if guest.blank?

    Array(phones).each do |num|
      next if num.blank?
      guest.guest_phone_numbers.find_or_create_by!(number: num)
    end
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
  end

  # ============================================================
  # ERROR HANDLERS
  # ============================================================

  def render_argument_error(e)
    render json: { errors: { base: [e.message] } },
           status: :unprocessable_entity
  end

  def render_validation_error(e)
    render json: { errors: e.record.errors },
           status: :unprocessable_entity
  end

  def render_generic_error(e)
    render json: { errors: { base: [e.message] } },
           status: :unprocessable_entity
  end
end
