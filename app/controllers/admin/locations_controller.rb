module Admin
  class LocationsController < BaseController
    before_action :set_location, only: %i[show edit update]

    def index
      @search_query = params[:q].to_s.strip
      @view_mode = params[:view].presence_in(%w[cards table]) || "cards"

      scope = locations_index_scope

      respond_to do |format|
        format.html do
          @pagy, @locations = pagy(:offset, scope)
        end
        format.csv do
          send_data locations_csv(scope),
                    filename: "locations-#{Date.current.iso8601}.csv",
                    type: "text/csv; charset=utf-8",
                    disposition: "attachment"
        end
      end
    end

    def show
    end

    def new
      @location = Location.new(status: :active)
    end

    def create
      @location = Location.new(location_params)
      if @location.save
        redirect_to admin_location_path(@location), notice: "Location created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @location.update(location_params)
        redirect_to admin_location_path(@location), notice: "Location updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def locations_index_scope
      scope = ::Location.order(:name)

      if @search_query.present?
        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@search_query)}%"
        scope = scope.where(
          "locations.name ILIKE :q OR locations.city ILIKE :q OR locations.state ILIKE :q OR " \
          "locations.address_line_1 ILIKE :q OR locations.status::text ILIKE :q OR locations.email ILIKE :q",
          q: pattern
        )
      end

      scope
    end

    def locations_csv(locations)
      require "csv"

      bom = "\uFEFF"
      bom + CSV.generate(headers: true) do |csv|
        csv << ["Name", "Status", "City", "State", "Address", "Phone", "Email"]
        locations.each do |loc|
          csv << [
            loc.name,
            loc.status.humanize,
            loc.city,
            loc.state,
            loc.full_address,
            loc.phone,
            loc.email
          ]
        end
      end
    end

    def set_location
      @location = Location.find(params[:id])
    end

    def location_params
      params.require(:location).permit(
        :name,
        :address_line_1,
        :address_line_2,
        :city,
        :state,
        :postal_code,
        :country,
        :latitude,
        :longitude,
        :phone,
        :email,
        :status
      )
    end
  end
end
