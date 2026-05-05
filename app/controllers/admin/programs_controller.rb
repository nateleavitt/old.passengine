module Admin
  class ProgramsController < BaseController
    before_action :set_program, only: %i[show edit update]

    def index
      @search_query = params[:q].to_s.strip
      @view_mode = params[:view].presence_in(%w[cards table]) || "cards"

      scope = programs_index_scope

      respond_to do |format|
        format.html do
          @pagy, @programs = pagy(:offset, scope)
        end
        format.csv do
          send_data programs_csv(scope),
                    filename: "programs-#{Date.current.iso8601}.csv",
                    type: "text/csv; charset=utf-8",
                    disposition: "attachment"
        end
      end
    end

    def show
      authorize @program, :show?
    end

    def new
      @program = Program.new(status: :draft, timezone: "America/Chicago")
      authorize @program, :create?
    end

    def create
      @program = Program.new(program_params)
      authorize @program, :create?

      if @program.save
        @program.program_admins.create!(user: current_user, role: :owner, active: true)
        redirect_to admin_program_path(@program), notice: "Program created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      authorize @program, :update?
    end

    def update
      authorize @program, :update?
      if @program.update(program_params)
        redirect_to admin_program_path(@program), notice: "Program updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def programs_index_scope
      scope = policy_scope(Program).order(:name)

      if @search_query.present?
        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@search_query)}%"
        scope = scope.where(
          "programs.name ILIKE :q OR programs.subdomain ILIKE :q OR programs.description ILIKE :q OR programs.status::text ILIKE :q OR " \
          "programs.support_email ILIKE :q",
          q: pattern
        )
      end

      scope
    end

    def programs_csv(programs)
      require "csv"

      bom = "\uFEFF"
      bom + CSV.generate(headers: true) do |csv|
        csv << ["Name", "Subdomain", "Status", "Timezone", "Support email", "Support phone"]
        programs.each do |p|
          csv << [
            p.name,
            p.subdomain,
            p.status.humanize,
            p.timezone,
            p.support_email,
            p.support_phone
          ]
        end
      end
    end

    def set_program
      @program = policy_scope(Program).find(params[:id])
    end

    def program_params
      params.require(:program).permit(
        :name,
        :subdomain,
        :description,
        :status,
        :support_email,
        :support_phone,
        :timezone
      )
    end
  end
end
