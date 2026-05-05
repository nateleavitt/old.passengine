module Admin
  class ProgramOfferingsController < BaseController
    before_action :set_program
    before_action :set_offering, only: %i[edit update]

    def index
      authorize @program, :show?

      @search_query = params[:q].to_s.strip
      @view_mode = params[:view].presence_in(%w[cards table]) || "cards"

      scope = offerings_index_scope

      respond_to do |format|
        format.html do
          @pagy, @offerings = pagy(:offset, scope)
        end
        format.csv do
          send_data offerings_csv(scope),
                    filename: "offerings-#{@program.name.parameterize}-#{Date.current.iso8601}.csv",
                    type: "text/csv; charset=utf-8",
                    disposition: "attachment"
        end
      end
    end

    def new
      authorize @program, :update?
      @offering = @program.program_offerings.build(currency: "USD", active: true)
    end

    def create
      authorize @program, :update?
      @offering = @program.program_offerings.build(offering_params)

      if @offering.save
        redirect_to admin_program_program_offerings_path(@program), notice: "Offering created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      authorize @program, :update?
    end

    def update
      authorize @program, :update?
      if @offering.update(offering_params)
        redirect_to admin_program_program_offerings_path(@program), notice: "Offering updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def offerings_index_scope
      scope = @program.program_offerings.order(:name)

      if @search_query.present?
        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@search_query)}%"
        scope = scope.where(
          "program_offerings.name ILIKE :q OR program_offerings.description ILIKE :q OR " \
          "program_offerings.billing_type::text ILIKE :q OR program_offerings.currency ILIKE :q OR " \
          "program_offerings.stripe_product_id ILIKE :q OR program_offerings.stripe_price_id ILIKE :q",
          q: pattern
        )
      end

      scope
    end

    def offerings_csv(offerings)
      require "csv"

      bom = "\uFEFF"
      bom + CSV.generate(headers: true) do |csv|
        csv << ["Name", "Billing type", "Price", "Currency", "Active", "Stripe product", "Stripe price", "Description"]
        offerings.each do |o|
          csv << [
            o.name,
            o.billing_type.humanize,
            o.price_dollars,
            o.currency,
            o.active? ? "Yes" : "No",
            o.stripe_product_id,
            o.stripe_price_id,
            o.description.to_s.truncate(500)
          ]
        end
      end
    end

    def set_program
      @program = policy_scope(Program).find(params[:program_id])
    end

    def set_offering
      @offering = @program.program_offerings.find(params[:id])
    end

    def offering_params
      params.require(:program_offering).permit(
        :name,
        :description,
        :billing_type,
        :price_cents,
        :currency,
        :active,
        :stripe_product_id,
        :stripe_price_id
      )
    end
  end
end
