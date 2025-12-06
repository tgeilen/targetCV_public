class AnonymousCvTrackingService
  def self.track_guest_download(cv_data, request_info = {})
    session_id = request_info[:session_id] || generate_session_id
    
    anonymous_cv = AnonymousCv.create!(
      session_id: session_id,
      ip_address: request_info[:ip_address],
      user_agent: request_info[:user_agent],
      target_role: cv_data&.dig('target_role'),
      target_company: cv_data&.dig('target_company'),
      cv_data_snapshot: cv_data,
      download_format: 'pdf'
    )
    
    anonymous_cv.mark_as_downloaded!
    anonymous_cv
  end

  def self.check_conversion(email, conversion_token = nil)
    return nil unless conversion_token.present?
    
    anonymous_cv = AnonymousCv.find_by(conversion_token: conversion_token)
    return nil unless anonymous_cv
    
    # Mark as converted (could add a converted_at timestamp and user_id in future)
    anonymous_cv.update(converted_at: Time.current, converted_email: email)
    anonymous_cv
  end

  def self.get_analytics_summary(timeframe = 7.days)
    scope = AnonymousCv.where('created_at > ?', timeframe.ago)
    
    {
      total_anonymous_cvs: scope.count,
      downloaded_cvs: scope.downloaded.count,
      average_cv_size: scope.average(:cv_data_size_bytes)&.to_i,
      top_target_roles: scope.group(:target_role).count.sort_by { |_, count| -count }.first(5),
      downloads_by_day: scope.downloaded.group_by_day(:downloaded_at).count
    }
  end

  private

  def self.generate_session_id
    "anon_#{SecureRandom.urlsafe_base64(16)}_#{Time.current.to_i}"
  end
end