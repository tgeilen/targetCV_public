# Email Setup Guide for cv-tool.com

## Overview

cv-tool.com now includes a complete email confirmation and password reset system using Devise. This guide explains how to set up and configure the email functionality.

## Features Implemented

### ✅ Email Confirmation
- New users must confirm their email address before signing in
- Automatic email sent upon registration
- Custom email templates with cv-tool.com branding
- Resend confirmation functionality
- Frontend components for confirmation flow

### ✅ Password Reset
- Users can request password reset via email
- Secure token-based reset process
- Custom email templates
- Frontend components for reset flow

### ✅ Development Tools
- Letter Opener gem for viewing emails in browser during development
- Comprehensive environment variable configuration
- Custom Devise controllers for API responses

## Quick Start

### 1. Environment Configuration

Copy the example environment file:
```bash
cp .env.example .env
```

Edit `.env` with your email configuration. For development, you can use Gmail:

```bash
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your-email@gmail.com
SMTP_PASSWORD=your-app-password  # Use App Password, not regular password
SMTP_DOMAIN=gmail.com
FROM_EMAIL=noreply@yourapp.com
APP_HOST=http://localhost:3000
```

### 2. Gmail App Password Setup (Development)

1. Enable 2-factor authentication on your Gmail account
2. Go to Google Account settings → Security → 2-Step Verification → App passwords
3. Generate an app password for "Mail"
4. Use this app password in your `.env` file

### 3. Start the Application

```bash
bundle install
rails db:migrate
rails server
```

### 4. Test Email Functionality

- Register a new account at `/signup`
- Check your browser for the confirmation email (Letter Opener will open it automatically)
- Click the confirmation link
- Try the forgot password flow at `/password/new`

## Email Providers

### Development
- **Letter Opener**: Emails open in your browser automatically
- **Gmail SMTP**: Use with app passwords for testing

### Production Options

#### SendGrid (Recommended)
```bash
SENDGRID_API_KEY=your_api_key
SENDGRID_USERNAME=apikey
```

#### Mailgun
```bash
MAILGUN_API_KEY=your_api_key
MAILGUN_DOMAIN=your_domain.com
```

#### AWS SES
```bash
AWS_ACCESS_KEY_ID=your_access_key
AWS_SECRET_ACCESS_KEY=your_secret_key
AWS_REGION=us-east-1
```

#### Postmark
```bash
POSTMARK_API_TOKEN=your_api_token
```

## Frontend Routes

The following routes are now available:

- `/signup` - User registration with email confirmation
- `/login` - Sign in with confirmation check
- `/password/new` - Request password reset
- `/password/edit` - Reset password with token
- `/users/confirmation` - Email confirmation handler

## API Endpoints

### Authentication
- `POST /api/users` - Create user account
- `POST /api/users/signin` - Sign in user
- `POST /api/users/signout` - Sign out user
- `GET /api/users/current` - Get current user

### Email Confirmation
- `GET /users/confirmation` - Confirm email with token
- `POST /users/confirmation` - Resend confirmation email
- `POST /api/users/confirmation/resend` - API resend confirmation

### Password Reset
- `POST /users/password` - Request password reset
- `PUT /users/password` - Reset password with token

## User Flow

### Registration Flow
1. User fills out registration form
2. Account created but not confirmed
3. Confirmation email sent automatically
4. User receives email with confirmation link
5. Clicking link confirms account and signs in user
6. User can now access protected features

### Sign In Flow
1. User enters credentials
2. System checks if email is confirmed
3. If not confirmed, shows resend option
4. If confirmed, user is signed in
5. Redirected to dashboard

### Password Reset Flow
1. User clicks "Forgot Password" on login page
2. Enters email address
3. Reset email sent if account exists
4. User clicks reset link in email
5. Enters new password
6. Password updated, user can sign in

## Email Templates

The application includes custom branded email templates:

- **Confirmation instructions**: Welcome email with confirmation link
- **Password reset**: Secure password reset instructions  
- **Email changed**: Notification when email is updated
- **Password changed**: Confirmation of password changes

All templates feature:
- cv-tool.com branding and styling
- Responsive design for mobile devices
- Clear call-to-action buttons
- Professional layout and typography

## Security Features

- Email confirmation tokens expire after 1 day
- Password reset tokens expire after 6 hours
- CSRF protection on all forms
- Secure token generation using Devise
- Password confirmation required for resets

## Troubleshooting

### Emails Not Sending
1. Check your `.env` file configuration
2. Verify SMTP credentials
3. Check Rails logs for error messages
4. Test with Letter Opener in development

### Gmail Issues
- Ensure 2-factor authentication is enabled
- Use App Password, not regular password
- Check Gmail security settings

### Confirmation Links Not Working
- Verify `APP_HOST` is set correctly in `.env`
- Check that routes are properly configured
- Ensure frontend routes match backend expectations

### Token Expired Errors
- Confirmation tokens expire after 1 day
- Password reset tokens expire after 6 hours
- Users can request new tokens via resend functionality

## Production Deployment

### Environment Variables
Ensure these are set in your production environment:
```bash
RAILS_ENV=production
SECRET_KEY_BASE=your_production_secret
APP_HOST=https://your-domain.com
FROM_EMAIL=noreply@your-domain.com
FORCE_SSL=true
```

### Email Service Configuration
Choose and configure one of the production email services (SendGrid recommended).

### SSL Certificate
Ensure your domain has a valid SSL certificate for secure email links.

## Customization

### Email Templates
Modify the templates in `app/views/devise/mailer/` to match your branding.

### Email Content
Edit the mailer class in `app/mailers/custom_devise_mailer.rb` to customize subject lines and content.

### Frontend Components
Customize the Vue.js components in `app/javascript/components/` for different styling or functionality.

### Email Settings
Modify `config/initializers/devise.rb` to change token expiration times or other Devise settings.

## Support

If you encounter issues:
1. Check the Rails logs: `tail -f log/development.log`
2. Verify environment variables are loaded
3. Test email configuration with a simple test email
4. Review the troubleshooting section above

The email system is now fully functional and ready for both development and production use!