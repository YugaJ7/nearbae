// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_title => 'Nearbae';

  @override
  String get app_connecting_banner => 'Connecting to Nearbae…';

  @override
  String get home_placeholder_title => 'Nearbae is getting ready';

  @override
  String get home_placeholder_body =>
      'Pool quick-commerce orders with neighbours in your hostel, PG or flat.';

  @override
  String get home_placeholder_theme_label => 'Theme';

  @override
  String get settings_theme_system => 'System';

  @override
  String get settings_theme_light => 'Light';

  @override
  String get settings_theme_dark => 'Dark';

  @override
  String get splash_tagline => 'Your ₹50 craving, without the ₹30 fee.';

  @override
  String get splash_get_started => 'Get started';

  @override
  String get splash_logo_label => 'Nearbae logo';

  @override
  String onboarding_step_counter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get onboarding_skip => 'Skip';

  @override
  String get onboarding_next => 'Next';

  @override
  String get onboarding_continue_to_sign_in => 'Continue to sign in';

  @override
  String get onboarding_fee_title => 'Skip the delivery fee.';

  @override
  String get onboarding_fee_body =>
      'Add your small order to a neighbour’s and reach the free-delivery minimum together.';

  @override
  String get onboarding_fee_hint => '₹50 snack · ₹30 fee saved';

  @override
  String get onboarding_fee_illustration_label =>
      'A receipt with an extra item added';

  @override
  String get onboarding_neighbours_title => 'Find someone nearby.';

  @override
  String get onboarding_neighbours_body =>
      'See verified neighbours with a live order. Tap to ask if they can add your item.';

  @override
  String get onboarding_neighbours_hint => 'Closest neighbours appear first';

  @override
  String get onboarding_neighbours_you => 'You';

  @override
  String get onboarding_neighbours_sample_name_one => 'Riya';

  @override
  String get onboarding_neighbours_sample_name_two => 'Kunal';

  @override
  String get onboarding_neighbours_illustration_label =>
      'A map showing you and two neighbours close by';

  @override
  String get onboarding_safely_title => 'Pool orders safely.';

  @override
  String get onboarding_safely_body =>
      'Join a verified or women-only circle. Agree on payment first and meet at a shared spot.';

  @override
  String get onboarding_safely_hint =>
      'Users order in the official apps. Nearbae helps you find each other.';

  @override
  String get onboarding_safely_illustration_label =>
      'A shield with a check mark';

  @override
  String get auth_signin_title => 'Sign in to Nearbae';

  @override
  String get auth_signin_body =>
      'Use your Google account or get a sign-in link by email. No password needed.';

  @override
  String get auth_signin_google => 'Continue with Google';

  @override
  String get auth_signin_email => 'Continue with email';

  @override
  String get auth_signin_age_note =>
      'Nearbae is only for people aged 18 or older.';

  @override
  String get auth_signin_google_failed =>
      'Couldn’t sign in with Google. Please try again.';

  @override
  String get auth_signing_in => 'Signing you in…';

  @override
  String get auth_email_title => 'What’s your email?';

  @override
  String get auth_email_body =>
      'We’ll send you a link to sign in. No password needed.';

  @override
  String get auth_email_field_label => 'Email';

  @override
  String get auth_email_field_hint => 'you@example.com';

  @override
  String get auth_email_invalid => 'Enter a valid email address.';

  @override
  String get auth_email_send => 'Send sign-in link';

  @override
  String get auth_check_title => 'Check your email';

  @override
  String auth_check_body(String email) {
    return 'We sent a sign-in link to $email. Open it on this phone to continue.';
  }

  @override
  String get auth_check_open_mail => 'Open mail app';

  @override
  String get auth_check_no_mail_app =>
      'No email app found. Open your email to find the link.';

  @override
  String get auth_check_resend => 'Resend link';

  @override
  String auth_check_resend_in(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String get auth_check_resent => 'New link sent.';

  @override
  String get auth_check_change_email => 'Use a different email';

  @override
  String get auth_link_invalid_title => 'Link expired or invalid';

  @override
  String get auth_link_invalid_body =>
      'Sign-in links work once and expire after a while. Ask for a new one.';

  @override
  String get auth_link_invalid_resend => 'Send a new link';

  @override
  String get auth_link_confirm_title => 'Confirm your email';

  @override
  String get auth_link_confirm_body =>
      'This link was opened on a different device. Enter the email you used to request it.';

  @override
  String get auth_link_confirm_submit => 'Continue';

  @override
  String get legal_accept_title => 'Before you start';

  @override
  String get legal_accept_body =>
      'Nearbae is only for people aged 18 or older. Please confirm and review our terms.';

  @override
  String get legal_accept_age => 'I’m 18 years or older';

  @override
  String legal_accept_terms(String termsLink, String privacyLink) {
    return 'I agree to the $termsLink and $privacyLink';
  }

  @override
  String get legal_terms_link_text => 'Terms';

  @override
  String get legal_privacy_link_text => 'Privacy Policy';

  @override
  String get legal_accept_continue => 'Agree and continue';

  @override
  String get legal_reaccept_title => 'We’ve updated our terms';

  @override
  String get legal_reaccept_body =>
      'Please review and accept the updated Terms and Privacy Policy to keep using Nearbae.';

  @override
  String get legal_terms_title => 'Terms & Conditions';

  @override
  String get legal_privacy_title => 'Privacy Policy';

  @override
  String legal_version_label(String version, String date) {
    return 'Version $version · effective $date';
  }

  @override
  String get profile_setup_header_title => 'Your profile';

  @override
  String get profile_setup_title => 'Your profile';

  @override
  String get profile_setup_avatar_title => 'Choose a colour';

  @override
  String get profile_setup_avatar_subtitle => 'Your initial is shown on it';

  @override
  String get profile_avatar_colour_blue => 'Blue';

  @override
  String get profile_avatar_colour_amber => 'Amber';

  @override
  String get profile_avatar_colour_teal => 'Teal';

  @override
  String get profile_avatar_colour_coral => 'Coral';

  @override
  String get profile_avatar_colour_neutral => 'Grey';

  @override
  String profile_avatar_colour_selected(String colour) {
    return '$colour, selected';
  }

  @override
  String get profile_setup_name_label => 'Name';

  @override
  String get profile_setup_name_hint => 'e.g. Aman Kumar';

  @override
  String get profile_setup_name_required => 'Enter your name.';

  @override
  String get profile_setup_name_too_long => 'Use 40 characters or fewer.';

  @override
  String get profile_setup_gender_label => 'Gender';

  @override
  String get profile_setup_gender_woman => 'Woman';

  @override
  String get profile_setup_gender_man => 'Man';

  @override
  String get profile_setup_gender_other => 'Other';

  @override
  String get profile_setup_gender_prefer_not => 'Prefer not to say';

  @override
  String get profile_setup_gender_required => 'Choose an option.';

  @override
  String get profile_setup_gender_help =>
      'Gender is used for women-only circle eligibility.';

  @override
  String get profile_setup_upi_label => 'UPI ID · Optional';

  @override
  String get profile_setup_upi_hint => 'e.g. aman@upi';

  @override
  String get profile_setup_upi_invalid =>
      'Enter a valid UPI ID, like name@bank.';

  @override
  String get profile_setup_upi_help =>
      'Payments go directly to the host in your chosen UPI app.';

  @override
  String get profile_setup_continue => 'Continue';

  @override
  String get home_placeholder_logout => 'Log out';

  @override
  String get home_logout_confirm_title => 'Log out?';

  @override
  String get home_logout_confirm_body =>
      'You will need to sign in again to access Nearbae.';

  @override
  String get home_logout_confirm_action => 'Log out';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_retry => 'Try again';

  @override
  String get common_back => 'Back';

  @override
  String get common_loading_label => 'Loading';

  @override
  String get error_unauthenticated =>
      'Your session ended. Please sign in again.';

  @override
  String get error_email_not_verified =>
      'Verify your email address to continue.';

  @override
  String get error_app_check_failed =>
      'We couldn’t verify this copy of the app. Update Nearbae and try again.';

  @override
  String error_account_suspended(String email) {
    return 'Your account is suspended. Contact $email for help.';
  }

  @override
  String get error_account_deleted => 'This account has been deleted.';

  @override
  String get error_legal_acceptance_required =>
      'Please accept the Terms and Privacy Policy to continue.';

  @override
  String get error_legal_version_outdated =>
      'The terms were just updated. Please review them again.';

  @override
  String get error_age_confirmation_required =>
      'You must be 18 or older to use Nearbae.';

  @override
  String get error_invalid_upi_id => 'That UPI ID doesn’t look right.';

  @override
  String get error_validation_failed => 'Please check the highlighted fields.';

  @override
  String get error_throttled =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get error_update_required => 'Please update Nearbae to continue.';

  @override
  String get error_network => 'No internet connection.';

  @override
  String get error_server_waking =>
      'Nearbae is waking up. This can take up to a minute.';

  @override
  String get error_unknown => 'Something went wrong. Please try again.';
}
