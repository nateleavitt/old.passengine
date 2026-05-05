module Staff
  class LocationsController < BaseController
    skip_before_action :set_current_location, only: %i[new create]

    def index
      @search_query = params[:q].to_s.strip
      @view_mode = params[:view].presence_in(%w[cards table]) || "cards"

      scope = locations_scope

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

    def new
      @location = ::Location.new
      authorize @location, :create?
    end

    def create
      @location = ::Location.new(staff_location_params)
      authorize @location, :create?
      @location.status = :pending

      ActiveRecord::Base.transaction do
        @location.save!
        ::LocationStaff.create!(location: @location, user: current_user, role: :owner, active: true)
      end

      session[:staff_location_id] = @location.id
      redirect_to staff_root_path,
        notice: "Location added. It stays pending until a program admin activates it and links programs."
    rescue ActiveRecord::RecordInvalid
      render :new, status: :unprocessable_entity
    end

    def switch
      loc = policy_scope(::Location).find(params[:location_id])
      session[:staff_location_id] = loc.id
      redirect_to staff_root_path, notice: "Switched to #{loc.name}."
    end

    private

    def locations_scope
      scope = policy_scope(::Location)

      if @search_query.present?
        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@search_query)}%"
        scope = scope.where(
          "locations.name ILIKE :q OR locations.city ILIKE :q OR locations.state ILIKE :q OR " \
          "locations.address_line_1 ILIKE :q OR locations.status::text ILIKE :q",
          q: pattern
        )
      end

      scope.order(:name)
    end

    def locations_csv(locations)
      require "csv"

      bom = "\uFEFF"
      bom + CSV.generate(headers: true) do |csv|
        csv << ["Name", "Status", "City", "State", "Address"]
        locations.each do |loc|
          csv << [loc.name, loc.status.humanize, loc.city, loc.state, loc.full_address]
        end
      end
    end

    def staff_location_params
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
        :email
      )
    end
  end
end
