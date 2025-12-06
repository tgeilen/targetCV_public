module ApplicationHelper
  # Format date range for CV entries
  def format_date_range(start_month, start_year, end_month, end_year, is_current = false)
    start_date = format_date(start_month, start_year)
    end_date = is_current ? 'Present' : format_date(end_month, end_year)
    
    return "Since #{start_date}" if is_current && start_date.present?
    return start_date if start_date == end_date
    return "#{start_date} - #{end_date}" if start_date.present? && end_date.present?
    ""
  end

  private

  def format_date(month, year)
    return "" if year.blank?
    return year.to_s if month.blank?
    
    begin
      date = Date.new(year.to_i, month.to_i, 1)
      date.strftime('%b %Y')
    rescue
      year.to_s
    end
  end
end
