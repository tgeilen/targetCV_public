class CustomDeviseMailer < Devise::Mailer
  helper :application
  include Devise::Controllers::UrlHelpers
  default template_path: 'devise/mailer'

  def confirmation_instructions(record, token, opts = {})
    @token = token
    @resource = record
    @app_name = ENV.fetch('APP_NAME', 'cv-tool.com')
    @app_url = ENV.fetch('FRONTEND_URL', 'http://localhost:3000')
    
    # Attach logo from the correct location
    logo_path = Rails.root.join('app', 'javascript', 'assets', 'icons', 'cv-tool.png')
    if File.exist?(logo_path)
      attachments.inline['cv-tool.png'] = File.read(logo_path)
    end
    
    mail(
      to: @resource.email,
      subject: "Welcome to #{@app_name} - Please confirm your email",
      from: ENV.fetch('MAILER_FROM', 'noreply@cv-tool.com')
    )
  end

  def reset_password_instructions(record, token, opts = {})
    @token = token
    @resource = record
    @app_name = ENV.fetch('APP_NAME', 'cv-tool.com')
    @app_url = ENV.fetch('FRONTEND_URL', 'http://localhost:3000')
    
    # Attach logo from the correct location
    logo_path = Rails.root.join('app', 'javascript', 'assets', 'icons', 'cv-tool.png')
    if File.exist?(logo_path)
      attachments.inline['cv-tool.png'] = File.read(logo_path)
    end
    
    mail(
      to: @resource.email,
      subject: "#{@app_name} - Reset your password",
      from: ENV.fetch('MAILER_FROM', 'noreply@cv-tool.com')
    )
  end

  def email_changed(record, opts = {})
    @resource = record
    @app_name = ENV.fetch('APP_NAME', 'cv-tool.com')
    @app_url = ENV.fetch('FRONTEND_URL', 'http://localhost:3000')
    
    # Attach logo from the correct location
    logo_path = Rails.root.join('app', 'javascript', 'assets', 'icons', 'cv-tool.png')
    if File.exist?(logo_path)
      attachments.inline['cv-tool.png'] = File.read(logo_path)
    end
    
    mail(
      to: @resource.email,
      subject: "#{@app_name} - Email address changed",
      from: ENV.fetch('MAILER_FROM', 'noreply@cv-tool.com')
    )
  end

  def password_change(record, opts = {})
    @resource = record
    @app_name = ENV.fetch('APP_NAME', 'cv-tool.com')
    @app_url = ENV.fetch('FRONTEND_URL', 'http://localhost:3000')
    
    # Attach logo from the correct location
    logo_path = Rails.root.join('app', 'javascript', 'assets', 'icons', 'cv-tool.png')
    if File.exist?(logo_path)
      attachments.inline['cv-tool.png'] = File.read(logo_path)
    end
    
    mail(
      to: @resource.email,
      subject: "#{@app_name} - Password changed successfully",
      from: ENV.fetch('MAILER_FROM', 'noreply@cv-tool.com')
    )
  end
end