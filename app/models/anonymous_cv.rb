class AnonymousCv < ApplicationRecord
  validates :session_id, presence: true
  validates :cv_data_snapshot, presence: true
  validates :conversion_token, uniqueness: true, allow_blank: true

  before_create :generate_conversion_token
  before_create :calculate_cv_data_size

  scope :downloaded, -> { where.not(downloaded_at: nil) }
  scope :not_downloaded, -> { where(downloaded_at: nil) }
  scope :recent, -> { where('created_at > ?', 7.days.ago) }
  scope :converted, -> { where.not(conversion_token: nil) }

  def downloaded?
    downloaded_at.present?
  end

  def mark_as_downloaded!
    update!(downloaded_at: Time.current)
  end

  def converted?
    # This would be checked when a user signs up with the same conversion token
    false # TODO: Implement conversion checking logic
  end

  def to_analytics_hash
    {
      id: id,
      session_id: session_id,
      ip_address: ip_address,
      target_role: target_role,
      target_company: target_company,
      cv_data_size_bytes: cv_data_size_bytes,
      downloaded: downloaded?,
      downloaded_at: downloaded_at,
      created_at: created_at,
      conversion_token: conversion_token
    }
  end

  private

  def generate_conversion_token
    self.conversion_token = SecureRandom.urlsafe_base64(32)
  end

  def calculate_cv_data_size
    if cv_data_snapshot.present?
      self.cv_data_size_bytes = cv_data_snapshot.to_json.bytesize
    end
  end
end