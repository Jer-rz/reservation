# app/services/reservation_params_normalizer.rb
class ReservationParamsNormalizer
  def initialize(params)
    @params = params
  end

  def call
    normalized = {}

    NORMALIZED_FIELDS.each do |key, paths|
      normalized[key] = fetch_first_present(*paths)
    end

    normalized[:guest] = normalize_guest_params

    normalized
  end

  private

  attr_reader :params

  NORMALIZED_FIELDS = {
    start_date: [
      :start_date,
      [:reservation, :start_date]
    ],
    end_date: [
      :end_date,
      [:reservation, :end_date]
    ],
    nights: [
      :nights,
      [:reservation, :nights]
    ],
    guests: [
      :guests,
      [:reservation, :number_of_guests]
    ],
    adults: [
      :adults,
      [:reservation, :guest_details, :number_of_adults]
    ],
    children: [
      :children,
      [:reservation, :guest_details, :number_of_children]
    ],
    infants: [
      :infants,
      [:reservation, :guest_details, :number_of_infants]
    ],
    status: [
      :status,
      [:reservation, :status_type]
    ],
    currency: [
      :currency,
      [:reservation, :host_currency]
    ],
    payout_price: [
      :payout_price,
      [:reservation, :expected_payout_amount]
    ],
    security_price: [
      :security_price,
      [:reservation, :listing_security_price_accurate]
    ],
    total_price: [
      :total_price,
      [:reservation, :total_paid_amount_accurate]
    ]
  }.freeze

  GUEST_FIELDS = {
    id: [
      [:guest, :id],
      [:reservation, :guest_id]
    ],
    first_name: [
      [:guest, :first_name],
      [:reservation, :guest_first_name]
    ],
    last_name: [
      [:guest, :last_name],
      [:reservation, :guest_last_name]
    ],
    email: [
      [:guest, :email],
      [:reservation, :guest_email]
    ]
  }.freeze

  def normalize_guest_params
    guest = {}

    GUEST_FIELDS.each do |key, paths|
      guest[key] = fetch_first_present(*paths)
    end

    guest[:phones] =
      Array(
        fetch_first_present(
          [:guest, :phone],
          [:reservation, :guest_phone_numbers],
          :guest_phone_numbers
        )
      ).compact

    guest
  end

  def fetch_first_present(*paths)
    paths.each do |path|
      value =
        if path.is_a?(Array)
          params.dig(*path)
        else
          params[path]
        end

      return value if value.present?
    end

    nil
  end
end
