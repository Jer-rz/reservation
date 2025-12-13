require "rails_helper"

RSpec.describe BookingsController, type: :controller do
  describe "POST #create" do
    let!(:guest) { create(:guest) }

    let(:base_params) do
      {
        start_date: Date.today + 1,
        end_date:   Date.today + 5,
        nights:     4,
        guests:     2,
        adults:     2,
        children:   0,
        infants:    0,
        status:     "accepted",
        currency:   "USD",
        payout_price:   "100.00",
        security_price: "50.00",
        total_price:    "150.00"
      }
    end

    let(:guest_params) do
      {
        id: guest.id,
        first_name: guest.first_name,
        last_name:  guest.last_name,
        email:      guest.email,
        phone:      guest.guest_phone_numbers.first.number
      }
    end

    context "when request is valid" do
      it "creates a booking" do
        expect {
          post :create, params: base_params.merge(guest: guest_params)
        }.to change(Booking, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end

    context "when guest param is missing" do
      it "returns argument error" do
        post :create, params: base_params

        json = JSON.parse(response.body)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json["errors"]["base"])
          .to include("Guest email is required")
      end
    end
    context "when guest validation fails" do
      it "returns guest validation errors" do
        invalid_guest = Guest.new
        invalid_guest.errors.add(:email, "is invalid")

        allow_any_instance_of(Guest)
          .to receive(:save!)
          .and_raise(ActiveRecord::RecordInvalid.new(invalid_guest))

        post :create, params: base_params.merge(guest: guest_params)

        json = JSON.parse(response.body)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json["errors"]["base"].first).to match(/email/i)
      end
    end


    context "when phone number creation fails" do
      it "returns phone validation error" do
        invalid_phone = GuestPhoneNumber.new
        invalid_phone.errors.add(:number, "is invalid")

        allow_any_instance_of(ActiveRecord::Associations::CollectionProxy)
          .to receive(:find_or_create_by!)
          .and_raise(ActiveRecord::RecordInvalid.new(invalid_phone))

        post :create, params: base_params.merge(guest: guest_params)

        json = JSON.parse(response.body)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json["errors"]["base"].first).to match(/invalid/i)
      end
    end



    context "when reservation creation fails" do
      it "returns reservation validation error" do
        invalid_booking = Booking.new
        invalid_booking.errors.add(:start_date, "can't be blank")

        allow_any_instance_of(Booking)
          .to receive(:save!)
          .and_raise(ActiveRecord::RecordInvalid.new(invalid_booking))

        post :create, params: base_params.merge(guest: guest_params)

        json = JSON.parse(response.body)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json["errors"]["base"].first).to match(/start date/i)
      end
    end


    context "when unexpected error occurs" do
      it "returns generic error" do
        allow_any_instance_of(BookingsController)
          .to receive(:create_reservation)
          .and_raise(StandardError.new("Unexpected failure"))

        post :create, params: base_params.merge(guest: guest_params)

        json = JSON.parse(response.body)

        expect(response).to have_http_status(:unprocessable_entity)
        expect(json["errors"]["base"]).to include("Unexpected failure")
      end
    end
  end
end
