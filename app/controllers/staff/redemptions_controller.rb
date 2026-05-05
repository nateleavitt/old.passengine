module Staff
  class RedemptionsController < BaseController
    def index
      authorize current_location, :create?, policy_class: RedemptionPolicy

      @search_query = params[:q].to_s.strip
      @view_mode = params[:view].presence_in(%w[cards table]) || "cards"

      scope = redemptions_scope

      respond_to do |format|
        format.html do
          @pagy, @redemptions = pagy(:offset, scope)
        end
        format.csv do
          send_data redemptions_csv(scope),
                    filename: redemptions_csv_filename,
                    type: "text/csv; charset=utf-8",
                    disposition: "attachment"
        end
      end
    end

    def new
      authorize current_location, :create?, policy_class: RedemptionPolicy
    end

    def lookup
      authorize current_location, :create?, policy_class: RedemptionPolicy
      @pass = Pass.find_by_public_code(params[:public_code])
      @validation = Redemptions::Validate.call(pass: @pass, location: current_location)
      authorize @pass, :redeem? if @pass
      render :lookup
    end

    def create
      authorize current_location, :create?, policy_class: RedemptionPolicy
      @pass = Pass.find(params[:pass_id])
      authorize @pass, :redeem?

      decision = params[:decision].to_s
      validation = Redemptions::Validate.call(pass: @pass, location: current_location)

      if decision == "deny"
        Redemption.create!(
          pass: @pass,
          program: @pass.program,
          location: current_location,
          household_member: @pass.household_member,
          redeemed_by_user: current_user,
          redeemed_at: Time.current,
          status: :denied,
          denial_reason: params[:denial_reason].presence || "Denied by staff",
          notes: params[:notes]
        )
        redirect_to new_staff_redemption_path, notice: "Redemption denied (logged)."
        return
      end

      unless validation.success?
        flash[:alert] = validation.errors.join(", ")
        redirect_to new_staff_redemption_path
        return
      end

      ApplicationRecord.transaction do
        @pass.increment!(:redemption_count)
        @pass.update!(status: :used_up) if @pass.redemption_limit_reached?

        Redemption.create!(
          pass: @pass,
          program: @pass.program,
          location: current_location,
          household_member: @pass.household_member,
          redeemed_by_user: current_user,
          redeemed_at: Time.current,
          status: :approved,
          notes: params[:notes]
        )
      end

      redirect_to new_staff_redemption_path, notice: "Pass approved. Enjoy your visit!"
    end

    private

    def redemptions_scope
      base = ::Redemption.where(location: current_location)

      if @search_query.present?
        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@search_query)}%"
        ids = base
          .left_joins(:household_member, :program, :pass, :redeemed_by_user)
          .where(
            "household_members.first_name ILIKE :q OR household_members.last_name ILIKE :q OR " \
            "programs.name ILIKE :q OR passes.public_code ILIKE :q OR redemptions.status::text ILIKE :q OR " \
            "users.first_name ILIKE :q OR users.last_name ILIKE :q",
            q: pattern
          )
          .distinct
          .pluck(:id)

        base = ::Redemption.where(id: ids)
      end

      base
        .includes(:household_member, :program, :pass, :redeemed_by_user, :location)
        .order(redeemed_at: :desc)
    end

    def redemptions_csv(redemptions)
      require "csv"

      bom = "\uFEFF"
      bom + CSV.generate(headers: true) do |csv|
        csv << ["Redeemed at", "Member", "Status", "Program", "Pass code", "Location", "Redeemed by", "Notes"]
        redemptions.each do |r|
          csv << [
            r.redeemed_at.in_time_zone.strftime("%Y-%m-%d %H:%M"),
            r.household_member.full_name,
            r.status.humanize,
            r.program.name,
            r.pass.public_code,
            r.location.name,
            r.redeemed_by_user.full_name,
            r.notes.to_s
          ]
        end
      end
    end

    def redemptions_csv_filename
      slug = current_location.name.parameterize.presence || "location-#{current_location.id}"
      "redemptions-#{slug}-#{Date.current.iso8601}.csv"
    end
  end
end
