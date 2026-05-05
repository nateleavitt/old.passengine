module ApplicationHelper
  STAFF_INDEX_ROUTES = %i[
    staff_purchasers_path
    staff_redemptions_path
    staff_location_staffs_path
    staff_locations_path
  ].freeze

  # Builds URLs for staff list pages (search, table view, pagination, CSV).
  def staff_filtered_path(route, base_filter = {}, view_mode: "cards", page: 1, format: nil)
    raise ArgumentError, "Unknown staff index route: #{route}" unless STAFF_INDEX_ROUTES.include?(route)

    h = base_filter.symbolize_keys.dup
    h[:view] = "table" if view_mode.to_s == "table"
    h[:page] = page if page.to_i > 1
    h[:format] = format if format
    h.compact_blank!
    public_send(route, h)
  end

  def staff_clear_search_path(route, view_mode)
    staff_filtered_path(route, {}, view_mode: view_mode)
  end

  ADMIN_INDEX_ROUTES = %i[
    admin_locations_path
    admin_programs_path
    admin_program_program_offerings_path
    admin_program_program_locations_path
  ].freeze

  # Builds URLs for admin list pages (search, table view, pagination, CSV).
  def admin_filtered_path(route, *path_args, base_filter: {}, view_mode: "cards", page: 1, format: nil)
    raise ArgumentError, "Unknown admin index route: #{route}" unless ADMIN_INDEX_ROUTES.include?(route)

    h = base_filter.symbolize_keys.dup
    h[:view] = "table" if view_mode.to_s == "table"
    h[:page] = page if page.to_i > 1
    h[:format] = format if format
    h.compact_blank!
    public_send(route, *path_args, h)
  end

  def admin_clear_search_path(route, *path_args, view_mode:)
    admin_filtered_path(route, *path_args, base_filter: {}, view_mode: view_mode)
  end

  def redemption_status_badge(status)
    key = status.to_s
    classes = case key
              when "approved"
                "rounded-full border border-emerald-500/50 bg-emerald-500/10 px-2 py-0.5 text-xs font-semibold text-emerald-300"
              when "denied"
                "rounded-full border border-rose-500/50 bg-rose-500/10 px-2 py-0.5 text-xs font-semibold text-rose-300"
              when "reversed"
                "rounded-full border border-amber-500/50 bg-amber-500/10 px-2 py-0.5 text-xs font-semibold text-amber-200"
              else
                "rounded-full border border-slate-600 bg-slate-800/60 px-2 py-0.5 text-xs font-semibold text-slate-300"
              end
    tag.span(key.humanize, class: classes)
  end
end
