module Staff
  class PurchasersController < BaseController
    def index
      authorize current_location, :view_purchasers?

      @search_query = params[:q].to_s.strip
      @view_mode = params[:view].presence_in(%w[cards table]) || "cards"
      enrollments_scope = purchasers_enrollments

      respond_to do |format|
        format.html do
          @pagy, @enrollments = pagy(:offset, enrollments_scope)
        end
        format.csv do
          send_data purchasers_csv(enrollments_scope),
                    filename: purchasers_csv_filename,
                    type: "text/csv; charset=utf-8",
                    disposition: "attachment"
        end
      end
    end

    private

    def purchasers_enrollments
      program_ids = current_location.program_locations.active_links.pluck(:program_id)

      enrollment_ids =
        if program_ids.any?
          ::Payment
            .where(status: :paid)
            .joins(:program_enrollment)
            .where(program_enrollments: { program_id: program_ids })
            .distinct
            .pluck(:program_enrollment_id)
        else
          []
        end

      scope = ::ProgramEnrollment.where(id: enrollment_ids)

      if @search_query.present?
        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@search_query)}%"
        scope = scope
          .left_joins(:purchaser_user, :household, :program, program_memberships: :household_member)
          .where(
            "users.first_name ILIKE :q OR users.last_name ILIKE :q OR users.email ILIKE :q OR " \
            "households.name ILIKE :q OR programs.name ILIKE :q OR " \
            "household_members.first_name ILIKE :q OR household_members.last_name ILIKE :q",
            q: pattern
          )
          .distinct
      end

      scope
        .includes(:purchaser_user, :household, :program, program_memberships: %i[household_member passes])
        .order(created_at: :desc)
    end

    def purchasers_csv(enrollments)
      require "csv"

      bom = "\uFEFF"
      bom + CSV.generate(headers: true) do |csv|
        csv << ["Purchaser name", "Email", "Enrollment status", "Program", "Household", "Members & passes"]
        enrollments.each do |enrollment|
          purchaser = enrollment.purchaser_user
          members_summary = enrollment.program_memberships.map do |m|
            n = m.household_member.full_name
            c = m.passes.size
            if c.positive?
              "#{n} (#{c} #{'pass'.pluralize(c)})"
            else
              "#{n} (no passes)"
            end
          end.join("; ")

          csv << [
            purchaser.full_name,
            purchaser.email,
            enrollment.status.humanize,
            enrollment.program.name,
            enrollment.household.name,
            members_summary
          ]
        end
      end
    end

    def purchasers_csv_filename
      slug = current_location.name.parameterize.presence || "location-#{current_location.id}"
      "purchasers-#{slug}-#{Date.current.iso8601}.csv"
    end
  end
end
