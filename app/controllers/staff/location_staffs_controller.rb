module Staff
  class LocationStaffsController < BaseController
    def index
      authorize current_location, :view_team?

      @search_query = params[:q].to_s.strip
      @view_mode = params[:view].presence_in(%w[cards table]) || "cards"

      scope = team_members_scope

      respond_to do |format|
        format.html do
          @pagy, @members = pagy(:offset, scope)
        end
        format.csv do
          send_data team_members_csv(scope),
                    filename: team_members_csv_filename,
                    type: "text/csv; charset=utf-8",
                    disposition: "attachment"
        end
      end
    end

    def new
      authorize current_location, :manage_team?
      @location_staff = LocationStaff.new(location: current_location, role: :staff)
    end

    def create
      authorize current_location, :manage_team?
      p = location_staff_params
      email = p[:email].to_s.strip.downcase

      if email.blank?
        build_form_for_rerender(p)
        @location_staff.errors.add(:email, "can't be blank")
        return render :new, status: :unprocessable_entity
      end

      role_str = p[:role].presence || "staff"
      unless LocationStaff.roles.key?(role_str)
        build_form_for_rerender(p)
        @location_staff.errors.add(:role, "is not a valid role")
        return render :new, status: :unprocessable_entity
      end

      if role_str == "owner" && !policy(current_location).assign_owner_role?
        build_form_for_rerender(p)
        @location_staff.errors.add(:role, "only an existing owner can assign the owner role")
        return render :new, status: :unprocessable_entity
      end

      existing_user = ::User.where("LOWER(email) = ?", email).first

      if existing_user.nil?
        if p[:password].blank?
          build_form_for_rerender(p)
          @location_staff.errors.add(:base, "New accounts need a temporary password (they can change it after signing in).")
          return render :new, status: :unprocessable_entity
        end

        existing_user = ::User.new(
          email: email,
          first_name: p[:first_name].to_s.strip,
          last_name: p[:last_name].to_s.strip,
          phone: p[:phone].to_s.strip.presence,
          password: p[:password],
          password_confirmation: p[:password_confirmation],
          status: :active
        )

        unless existing_user.save
          build_form_for_rerender(p)
          existing_user.errors.each do |err|
            @location_staff.errors.add(err.attribute, err.message)
          end
          return render :new, status: :unprocessable_entity
        end
      elsif p[:first_name].present? || p[:last_name].present?
        attrs = {}
        attrs[:first_name] = p[:first_name].to_s.strip if p[:first_name].present?
        attrs[:last_name] = p[:last_name].to_s.strip if p[:last_name].present?
        attrs[:phone] = p[:phone].to_s.strip.presence if p[:phone].present?
        existing_user.assign_attributes(attrs) if attrs.any?
        unless existing_user.save
          build_form_for_rerender(p)
          existing_user.errors.each do |err|
            @location_staff.errors.add(err.attribute, err.message)
          end
          return render :new, status: :unprocessable_entity
        end
      end

      if existing_user.id == current_user.id
        build_form_for_rerender(p)
        @location_staff.errors.add(:base, "You already have access at this location.")
        return render :new, status: :unprocessable_entity
      end

      membership = LocationStaff.find_or_initialize_by(location: current_location, user: existing_user)
      if membership.persisted? && membership.active?
        build_form_for_rerender(p)
        @location_staff.errors.add(:email, "is already on the team at this location.")
        return render :new, status: :unprocessable_entity
      end

      membership.role = role_str
      membership.active = true

      if membership.save
        redirect_to staff_location_staffs_path, notice: "#{existing_user.full_name} was added to the team."
      else
        build_form_for_rerender(p)
        membership.errors.each do |err|
          @location_staff.errors.add(err.attribute, err.message)
        end
        render :new, status: :unprocessable_entity
      end
    end

    private

    def team_members_scope
      scope = current_location.location_staffs.active.joins(:user)

      if @search_query.present?
        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(@search_query)}%"
        scope = scope.where(
          "users.first_name ILIKE :q OR users.last_name ILIKE :q OR users.email ILIKE :q OR location_staffs.role::text ILIKE :q",
          q: pattern
        )
      end

      scope.includes(:user).order(:role, "users.last_name", "users.first_name")
    end

    def team_members_csv(members)
      require "csv"

      bom = "\uFEFF"
      bom + CSV.generate(headers: true) do |csv|
        csv << ["Name", "Email", "Role"]
        members.each do |m|
          csv << [m.user.full_name, m.user.email, m.role.humanize]
        end
      end
    end

    def team_members_csv_filename
      slug = current_location.name.parameterize.presence || "location-#{current_location.id}"
      "team-#{slug}-#{Date.current.iso8601}.csv"
    end

    def location_staff_params
      params.require(:location_staff).permit(
        :email,
        :role,
        :first_name,
        :last_name,
        :phone,
        :password,
        :password_confirmation
      )
    end

    def build_form_for_rerender(p)
      @location_staff = LocationStaff.new(location: current_location, role: p[:role].presence || :staff)
      @location_staff.email = p[:email]
      @location_staff.first_name = p[:first_name]
      @location_staff.last_name = p[:last_name]
      @location_staff.phone = p[:phone]
    end
  end
end
