module Admin
  class ProgramLocationsController < BaseController
    before_action :set_program
    before_action :set_program_location, only: %i[edit update]

    def index
      authorize @program, :show?

      @search_query = params[:q].to_s.strip
      @view_mode = params[:view].presence_in(%w[cards table]) || "cards"

      scope = program_locations_index_scope

      respond_to do |format|
        format.html do
          @pagy, @program_locations = pagy(:offset, scope)
        end
        format.csv do
          send_data program_locations_csv(scope),
                    filename: "program-locations-#{@program.name.parameterize}-#{Date.current.iso8601}.csv",
                    type: "text/csv; charset=utf-8",
                    disposition: "attachment"
        end
      end
    end

    def new
      authorize @program, :update?
      @program_location = @program.program_locations.build(status: :invited, age_rule_type: :at_redemption)
    end

    def create
      authorize @program, :update?
      @program_location = @program.program_locations.build(program_location_params)
      @program_location.joined_at ||= Time.current

      if @program_location.save
        redirect_to admin_program_program_locations_path(@program), notice: "Location linked to program."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      authorize @program, :update?
    end

    def update
      authorize @program, :update?
      if @program_location.update(program_location_params)
        redirect_to admin_program_program_locations_path(@program), notice: "Participation updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def program_locations_index_scope
      scope = @program.program_locations.includes(:location).joins(:location).order("locations.name")

      if @search_query.present?
        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@search_query)}%"
        scope = scope.where(
          "locations.name ILIKE :q OR locations.city ILIKE :q OR locations.state ILIKE :q OR " \
          "program_locations.status::text ILIKE :q OR program_locations.age_rule_type::text ILIKE :q OR " \
          "CAST(program_locations.min_age AS TEXT) ILIKE :q OR CAST(program_locations.max_age AS TEXT) ILIKE :q",
          q: pattern
        )
      end

      scope
    end

    def program_locations_csv(program_locations)
      require "csv"

      bom = "\uFEFF"
      bom + CSV.generate(headers: true) do |csv|
        csv << ["Location", "City", "State", "Status", "Min age", "Max age", "Age rule", "Joined at"]
        program_locations.each do |pl|
          loc = pl.location
          csv << [
            loc.name,
            loc.city,
            loc.state,
            pl.status.humanize,
            pl.min_age,
            pl.max_age,
            pl.age_rule_type&.humanize,
            pl.joined_at&.in_time_zone&.strftime("%Y-%m-%d %H:%M")
          ]
        end
      end
    end

    def set_program
      @program = policy_scope(Program).find(params[:program_id])
    end

    def set_program_location
      @program_location = @program.program_locations.find(params[:id])
    end

    def program_location_params
      params.require(:program_location).permit(
        :location_id,
        :status,
        :min_age,
        :max_age,
        :age_rule_type,
        :eligibility_notes,
        :joined_at,
        :redemption_instructions
      )
    end
  end
end
