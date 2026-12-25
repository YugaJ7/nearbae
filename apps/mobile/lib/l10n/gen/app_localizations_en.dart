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
      'Join a verified circle. Agree on payment first and meet at a shared spot.';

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
      'Helps keep your profile complete. You can choose Prefer not to say.';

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
  String get home_join_circle_title => 'Join a circle to get verified';

  @override
  String get home_join_circle_body =>
      'Pool orders with neighbours in your hostel, PG or society.';

  @override
  String get home_join_circle_action => 'Join a circle';

  @override
  String get circles_choose_header => 'Your circle';

  @override
  String get circles_choose_title => 'Find your people.';

  @override
  String get circles_choose_body =>
      'Choose a hostel, PG or society to pool orders with verified neighbours.';

  @override
  String get circles_choose_search_label => 'Search circles';

  @override
  String get circles_choose_search_hint => 'Hostel C';

  @override
  String circles_choose_tile_subtitle(String city, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verified members',
      one: '1 verified member',
    );
    return '$city · $_temp0';
  }

  @override
  String get circles_choose_member_badge => 'Member';

  @override
  String get circles_choose_privacy_note =>
      'Your exact address stays private before a match.';

  @override
  String get circles_choose_skip => 'Skip, use location only';

  @override
  String get circles_choose_request_cta =>
      'Can’t find your circle? Request one';

  @override
  String get circles_choose_empty_title => 'No circles found';

  @override
  String get circles_choose_empty_body =>
      'Try another name or request a new circle for your place.';

  @override
  String circles_choose_distance(int meters) {
    return '~$meters m away';
  }

  @override
  String get circles_request_header => 'Your circle';

  @override
  String get circles_request_title => 'Can’t find your circle?';

  @override
  String get circles_request_body =>
      'Add your hostel, PG or society. You’ll be its first admin and can invite neighbours with a code.';

  @override
  String get circles_request_name_label => 'Circle name';

  @override
  String get circles_request_name_hint => 'e.g. Sunrise PG, Sector 62';

  @override
  String get circles_request_type_label => 'Type';

  @override
  String get circles_request_type_hostel => 'Hostel';

  @override
  String get circles_request_type_pg => 'PG';

  @override
  String get circles_request_type_society => 'Society';

  @override
  String get circles_request_type_flat => 'Flat';

  @override
  String get circles_request_type_office => 'Office';

  @override
  String get circles_request_city_label => 'City';

  @override
  String get circles_request_city_hint => 'e.g. Noida';

  @override
  String get circles_request_landmark_label => 'Landmark · Optional';

  @override
  String get circles_request_landmark_hint => 'e.g. Gate 2, main road';

  @override
  String get circles_request_use_location => 'Use current location';

  @override
  String get circles_request_privacy_note =>
      'Only people with your invite code can join.';

  @override
  String get circles_request_submit => 'Create circle';

  @override
  String get circles_request_success => 'Circle created';

  @override
  String get circles_verify_header => 'Verify your circle';

  @override
  String circles_verify_title(String circleName) {
    return 'Join $circleName';
  }

  @override
  String get circles_verify_body =>
      'Ask a resident or circle admin for an invite code.';

  @override
  String get circles_verify_code_label => 'Invite code';

  @override
  String get circles_verify_code_hint => 'e.g. 7KQ2M9XR';

  @override
  String get circles_verify_badge_info =>
      'You’ll get a verified badge after joining.';

  @override
  String get circles_verify_badge_note =>
      'Verified means you’re a member of a circle, not an identity check.';

  @override
  String get circles_verify_submit => 'Verify & join';

  @override
  String get circles_invite_title => 'Invite neighbours';

  @override
  String get circles_invite_body =>
      'Share this code or link with people in your circle so they can join and pool orders.';

  @override
  String get circles_invite_share => 'Share invite link';

  @override
  String get circles_invite_copy_code => 'Copy code';

  @override
  String get circles_invite_code_copied => 'Code copied';

  @override
  String circles_invite_share_message(String circleName, String url) {
    return 'Join $circleName on Nearbae: $url';
  }

  @override
  String get location_set_header => 'Your location';

  @override
  String get location_set_title => 'Where are you ordering from?';

  @override
  String get location_set_body =>
      'Set a location once to find neighbours nearby.';

  @override
  String get location_set_landmark_label => 'Nearby landmark';

  @override
  String get location_set_landmark_hint => 'Hostel C, main entrance';

  @override
  String get location_set_privacy_note =>
      'Your location stays on this phone and is only shared, approximately, while you search.';

  @override
  String get location_set_submit => 'Use this location';

  @override
  String get location_set_locating => 'Locating…';

  @override
  String get location_set_permission_rationale =>
      'Nearbae uses your location to find nearby circles and neighbours while you search.';

  @override
  String get location_off_title => 'Location is off';

  @override
  String get location_off_body =>
      'Turn on location to find circles and neighbours near you.';

  @override
  String get location_off_enable => 'Turn on location';

  @override
  String get location_off_open_settings => 'Open settings';

  @override
  String get location_off_timeout =>
      'Couldn’t get your location in time. Please try again.';

  @override
  String get location_off_skip => 'Skip for now';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_retry => 'Try again';

  @override
  String get common_back => 'Back';

  @override
  String get common_loading_label => 'Loading';

  @override
  String get common_server_waking_title => 'Nearbae is waking up';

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
  String get error_throttled => 'Too many tries. Try again later.';

  @override
  String get error_circle_code_invalid =>
      'That invite code didn’t work. Check it and try again.';

  @override
  String get error_invite_attempts_locked =>
      'Too many wrong codes. Try again later.';

  @override
  String get error_circle_already_member =>
      'You’re already a member of this circle.';

  @override
  String get error_email_domain_no_match =>
      'Your email domain doesn’t match a circle yet.';

  @override
  String get error_last_admin =>
      'You’re the last admin of this circle. Add another admin before leaving.';

  @override
  String get error_not_circle_member => 'You aren’t a member of this circle.';

  @override
  String get error_update_required => 'Please update Nearbae to continue.';

  @override
  String get error_network => 'No internet connection.';

  @override
  String get error_server_waking =>
      'Nearbae is waking up. This can take up to a minute.';

  @override
  String get error_unknown => 'Something went wrong. Please try again.';

  @override
  String get error_intent_required =>
      'Post what you need first to see neighbours nearby.';

  @override
  String get error_intent_already_active => 'You already have an active post.';

  @override
  String get error_intent_not_active => 'This post is no longer active.';

  @override
  String get error_onboarding_incomplete =>
      'Finish setting up your profile first.';

  @override
  String nearby_distance_approx(int meters) {
    return '~$meters m';
  }

  @override
  String nearby_distance_away(int meters) {
    return '~$meters m away';
  }

  @override
  String nearby_range_within(int meters) {
    return 'Within $meters m';
  }

  @override
  String nearby_range_step(int meters) {
    return '$meters m';
  }

  @override
  String nearby_time_left_minutes(int minutes) {
    return 'Live for $minutes more min';
  }

  @override
  String get nearby_time_left_less_than_minute => 'Live for < 1 min';

  @override
  String nearby_amount_inr(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return '₹$amountString';
  }

  @override
  String nearby_free_delivery_gap(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return '₹$amountString to go';
  }

  @override
  String get intent_sheet_title => 'What do you need?';

  @override
  String get intent_sheet_edit_title => 'Edit your post';

  @override
  String get intent_sheet_ttl_note => 'Visible nearby for 30 minutes.';

  @override
  String get intent_sheet_mode_label => 'What are you doing?';

  @override
  String get intent_sheet_mode_need_item => 'Need an item';

  @override
  String get intent_sheet_mode_ordering => 'I’m ordering';

  @override
  String get intent_sheet_platform_label => 'Platform';

  @override
  String get intent_sheet_platform_blinkit => 'Blinkit';

  @override
  String get intent_sheet_platform_zepto => 'Zepto';

  @override
  String get intent_sheet_platform_instamart => 'Instamart';

  @override
  String get intent_sheet_platform_flipkart_minutes => 'Flipkart Minutes';

  @override
  String get intent_sheet_platform_bigbasket => 'bigbasket';

  @override
  String get intent_sheet_platform_amazon_now => 'Amazon Now';

  @override
  String get intent_sheet_item_label => 'Item';

  @override
  String get intent_sheet_item_hint => 'e.g. Cold coffee';

  @override
  String get intent_sheet_item_error =>
      'Enter what you need (up to 60 characters).';

  @override
  String get intent_sheet_amount_label => 'Your share (approx.)';

  @override
  String get intent_sheet_amount_hint => 'e.g. 58';

  @override
  String get intent_sheet_amount_error =>
      'Enter an amount between ₹1 and ₹1,00,000.';

  @override
  String get intent_sheet_cart_value_label => 'Current cart · Optional';

  @override
  String get intent_sheet_cart_value_hint => 'e.g. 140';

  @override
  String get intent_sheet_cart_value_error => 'Enter a valid amount.';

  @override
  String get intent_sheet_threshold_label => 'Free delivery at · Optional';

  @override
  String get intent_sheet_threshold_hint => 'e.g. 199';

  @override
  String get intent_sheet_delivery_fee_label => 'Delivery fee · Optional';

  @override
  String get intent_sheet_delivery_fee_hint => 'e.g. 30';

  @override
  String get intent_sheet_landmark_label => 'Landmark · Optional';

  @override
  String get intent_sheet_landmark_hint => 'e.g. Main gate';

  @override
  String get intent_sheet_radius_label => 'Distance';

  @override
  String get intent_sheet_move_location_label => 'Update my location';

  @override
  String get intent_sheet_move_location_subtitle =>
      'Use your current spot for this post';

  @override
  String get intent_sheet_submit_create => 'Find neighbours';

  @override
  String get intent_sheet_submit_edit => 'Save changes';

  @override
  String get intent_sheet_fixing_location => 'Getting your location…';

  @override
  String get intent_sheet_submitting => 'Posting…';

  @override
  String intent_sheet_throttled_seconds(int seconds) {
    return 'Try again in $seconds s';
  }

  @override
  String intent_sheet_throttled_minutes(int minutes) {
    return 'Try again in $minutes min';
  }

  @override
  String get intent_sheet_fallback_title => 'Use your saved place?';

  @override
  String intent_sheet_fallback_body(String landmark) {
    return 'We couldn’t get a fresh GPS fix. Post using $landmark?';
  }

  @override
  String get intent_sheet_fallback_body_no_landmark =>
      'We couldn’t get a fresh GPS fix. Post using your last saved place?';

  @override
  String get intent_sheet_fallback_confirm => 'Use saved place';

  @override
  String get intent_sheet_location_failed_title => 'Couldn’t get your location';

  @override
  String get intent_sheet_location_failed_service_off =>
      'Turn on device location services and try again.';

  @override
  String get intent_sheet_location_failed_denied =>
      'Allow location permission to find neighbours near you.';

  @override
  String get intent_sheet_location_failed_denied_forever =>
      'Location permission is off. Open settings to allow it.';

  @override
  String get intent_sheet_location_failed_timeout =>
      'Location took too long. Check your signal and try again.';

  @override
  String get intent_sheet_blocked_already_in_group =>
      'You’re already in an active group.';

  @override
  String intent_strip_need_item(String itemName, String amount) {
    return 'You need $itemName · $amount';
  }

  @override
  String intent_strip_ordering(String itemName, String amount) {
    return 'You’re ordering $itemName · $amount';
  }

  @override
  String intent_strip_platform_line(String platform, String timeLeft) {
    return '$platform · $timeLeft';
  }

  @override
  String intent_strip_expiring_soon(int minutes) {
    return 'Expiring in $minutes min';
  }

  @override
  String get intent_strip_edit => 'Edit';

  @override
  String get intent_strip_stop => 'Stop';

  @override
  String get intent_strip_stop_confirm_title => 'Stop searching?';

  @override
  String get intent_strip_stop_confirm_body =>
      'Neighbours nearby will no longer see your post.';

  @override
  String get intent_strip_stop_confirm_action => 'Stop post';

  @override
  String get intent_strip_renew => 'Renew';

  @override
  String get nearby_page_title => 'Nearby';

  @override
  String get nearby_radar_you => 'You';

  @override
  String nearby_radar_semantic(int count, int meters) {
    return 'Radar showing $count neighbours within $meters metres';
  }

  @override
  String get nearby_radar_hint => 'Tap a name to send a request';

  @override
  String get nearby_radar_approx_badge => 'Approximate locations';

  @override
  String nearby_results_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neighbours',
      one: '1 neighbour',
    );
    return '$_temp0';
  }

  @override
  String get nearby_results_sort => 'Closest first';

  @override
  String nearby_person_ordering_on(String platform) {
    return 'Ordering on $platform';
  }

  @override
  String nearby_person_needs_on(String platform) {
    return 'Needs on $platform';
  }

  @override
  String nearby_scanning_title(int meters) {
    return 'Looking within $meters m…';
  }

  @override
  String get nearby_scanning_body =>
      'We’ll widen the range automatically if nobody is nearby yet.';

  @override
  String get nearby_scanning_widening => 'Widening automatically';

  @override
  String get nearby_wait_in_background => 'Wait in background';

  @override
  String get nearby_nobody_title => 'Nobody nearby right now';

  @override
  String get nearby_nobody_body =>
      'We’ve widened to 500 m and will keep listening for new neighbours.';

  @override
  String get nearby_intent_required_title => 'Post what you need first';

  @override
  String get nearby_intent_required_body =>
      'Share what you’re ordering or need so neighbours nearby can find you.';

  @override
  String get nearby_intent_required_cta => 'What do you need?';

  @override
  String get nearby_intent_expired_title => 'Your post expired';

  @override
  String get nearby_intent_expired_body =>
      'Post again to stay visible nearby for another 30 minutes.';

  @override
  String get nearby_ended_post_again => 'Post again';

  @override
  String get nearby_intent_cancelled_title => 'Your post ended';

  @override
  String get nearby_intent_cancelled_body =>
      'Start a new post whenever you’re ready to pool an order.';

  @override
  String get nearby_intent_matched_title => 'You’re matched!';

  @override
  String get nearby_intent_matched_body =>
      'Your post matched with a neighbour.';

  @override
  String get nearby_offline_title => 'No internet connection';

  @override
  String get nearby_offline_body => 'Check your connection and try again.';

  @override
  String get nearby_server_waking_title => 'Nearbae is waking up';

  @override
  String get nearby_blocked_title => 'Can’t open Nearby right now';

  @override
  String get nearby_requests_phase5_stub => 'Requests arrive in Phase 5';

  @override
  String get home_title => 'Home';

  @override
  String get home_subtitle =>
      'Need an item or placing an order? Pool with neighbours nearby.';

  @override
  String get home_start_searching_cta => 'Start searching';

  @override
  String get home_live_strip_open_nearby => 'Open Nearby';

  @override
  String get dev_menu_title => 'Developer menu';

  @override
  String get dev_menu_gallery_button => 'Nearby & intent state gallery';

  @override
  String get dev_menu_env_section => 'Environment';

  @override
  String get dev_menu_api_url_label => 'API base URL';

  @override
  String get dev_menu_socket_status_label => 'Socket status';

  @override
  String get dev_menu_socket_connected => 'Connected';

  @override
  String get dev_menu_socket_connecting => 'Connecting';

  @override
  String get dev_menu_socket_disconnected => 'Disconnected';

  @override
  String get dev_menu_override_section => 'Location override';

  @override
  String get dev_menu_override_active =>
      'Override active (used instead of GPS)';

  @override
  String get dev_menu_override_inactive => 'Using device GPS';

  @override
  String get dev_menu_override_lat_hint => 'Latitude (-90 to 90)';

  @override
  String get dev_menu_override_lng_hint => 'Longitude (-180 to 180)';

  @override
  String get dev_menu_override_set_button => 'Set location override';

  @override
  String get dev_menu_override_clear_button => 'Clear location override';

  @override
  String get dev_menu_override_saved => 'Location override saved';

  @override
  String get dev_menu_override_cleared => 'Location override cleared';

  @override
  String get dev_menu_override_invalid =>
      'Enter valid latitude and longitude coordinates';

  @override
  String get dev_menu_seed_section => 'Local seed data';

  @override
  String get dev_menu_seed_button => 'Seed 5 people around me';

  @override
  String get dev_menu_clear_seed_button => 'Clear seed';

  @override
  String dev_menu_seed_success(int count) {
    return 'Seeded $count people nearby';
  }

  @override
  String get dev_menu_clear_seed_success => 'Cleared seeded people';

  @override
  String get dev_menu_seed_no_location =>
      'Set a location override or enable GPS first';

  @override
  String get dev_menu_seed_forbidden =>
      'Needs admin + ENABLE_DEV_ROUTES on a local server';

  @override
  String get dev_gallery_title => 'State gallery';

  @override
  String get dev_gallery_nearby_section => 'Nearby states';

  @override
  String get dev_gallery_sheet_section => 'Intent sheet statuses';

  @override
  String get notif_channel_nearby_orders_name => 'Nearby orders';

  @override
  String get notif_channel_nearby_orders_description =>
      'Someone nearby is ordering, or your search is ending';

  @override
  String get notif_channel_requests_name => 'Requests';

  @override
  String get notif_channel_requests_description =>
      'Requests to join an order and their answers';

  @override
  String get notif_channel_order_updates_name => 'Order updates';

  @override
  String get notif_channel_order_updates_description =>
      'Payments, order placed and delivery';

  @override
  String get notif_channel_order_runs_name => 'Order runs';

  @override
  String get notif_channel_order_runs_description =>
      'Scheduled order run reminders';

  @override
  String get notif_channel_messages_name => 'Messages';

  @override
  String get notif_channel_messages_description => 'Group chat messages';

  @override
  String get notif_channel_system_name => 'Account';

  @override
  String get notif_channel_system_description => 'Important account notices';

  @override
  String get notif_public_generic => 'New activity on Nearbae';

  @override
  String get push_permission_title => 'Know when someone says yes';

  @override
  String get push_permission_body =>
      'We\'ll notify you when someone nearby wants to join your order or accepts yours. You can change this anytime.';

  @override
  String get push_permission_allow => 'Allow notifications';

  @override
  String get push_permission_not_now => 'Not now';

  @override
  String get requests_ask_button => 'Ask';

  @override
  String requests_ask_semantic(String name) {
    return 'Ask $name to join';
  }

  @override
  String get requests_sent_title => 'Request sent';

  @override
  String requests_sent_waiting(String name) {
    return 'Waiting for $name…';
  }

  @override
  String get requests_sent_cancel => 'Cancel request';

  @override
  String requests_sent_seconds_left(int seconds) {
    return '${seconds}s left';
  }

  @override
  String get requests_slots_full => 'You can ask up to 3 people at a time';

  @override
  String requests_declined_toast(String name) {
    return '$name couldn\'t take it. Still searching nearby…';
  }

  @override
  String requests_expired_toast(String name) {
    return '$name didn\'t answer in time. Still searching nearby…';
  }

  @override
  String get requests_incoming_title => 'Request to join';

  @override
  String requests_incoming_add_body(String name, String amount) {
    return '$name wants to add 1 item ($amount) to your order';
  }

  @override
  String requests_incoming_together_body(String name, String platform) {
    return '$name wants to order together on $platform';
  }

  @override
  String requests_incoming_cart(String before, String after) {
    return 'Your cart: $before → $after';
  }

  @override
  String requests_incoming_over_free_delivery(String amount) {
    return '$amount over free delivery';
  }

  @override
  String get requests_incoming_accept => 'Accept';

  @override
  String get requests_incoming_decline => 'Decline';

  @override
  String get requests_incoming_expired_toast => 'This request has expired';

  @override
  String get requests_error_limit => 'You already have 3 requests waiting';

  @override
  String requests_error_rate(int minutes) {
    return 'Too many requests. Try again in $minutes min';
  }

  @override
  String get requests_error_not_available =>
      'This person is no longer available';

  @override
  String get requests_error_in_group => 'You\'re already in a group';

  @override
  String get requests_error_group_full => 'That group is full';

  @override
  String get requests_error_expired => 'This request has expired';

  @override
  String get requests_error_already_pending => 'You already asked this person';

  @override
  String get match_title => 'Match found!';

  @override
  String match_body(String name) {
    return 'You and $name can order together';
  }

  @override
  String match_amounts(
    String platform,
    String mine,
    String name,
    String theirs,
  ) {
    return '$platform · you $mine · $name $theirs';
  }

  @override
  String get match_open_group => 'Open group';

  @override
  String match_semantic(String name) {
    return 'Match found with $name';
  }

  @override
  String match_member_rating_up(int count) {
    return '👍 $count';
  }

  @override
  String match_member_rating_up_semantic(int count) {
    return '$count thumbs up';
  }

  @override
  String get intent_sheet_cart_label => 'Cart value';

  @override
  String get intent_sheet_cart_hint => 'e.g. 140';

  @override
  String get intent_sheet_cart_error => 'Enter your cart value (₹1–₹20,000).';

  @override
  String get intent_sheet_cart_aside => 'In your cart';

  @override
  String get intent_sheet_gap_label => 'Needed for free delivery';

  @override
  String get intent_sheet_gap_hint => 'e.g. 59';

  @override
  String get intent_sheet_gap_error => 'Enter an amount from ₹0 to ₹2,000.';

  @override
  String get intent_sheet_gap_aside => 'More to add';

  @override
  String intent_strip_cart_summary(String platform, String cart, String gap) {
    return '$platform · cart $cart · needs $gap';
  }

  @override
  String nearby_person_cart(String amount) {
    return 'Cart $amount';
  }

  @override
  String nearby_person_gap(String amount) {
    return '$amount to free delivery';
  }

  @override
  String get nearby_person_gap_done => 'Free delivery reached';

  @override
  String get nearby_person_closes_gap => 'Closes your gap';

  @override
  String nearby_group_name(String name, int count) {
    return '$name + $count';
  }

  @override
  String nearby_group_members(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0 in group';
  }

  @override
  String get nearby_group_join => 'Join';

  @override
  String nearby_group_semantic(
    int count,
    String platform,
    String amount,
    int meters,
  ) {
    return 'Group of $count on $platform, cart $amount, about $meters metres away';
  }

  @override
  String get nearby_results_best_fit => 'Best fit first';

  @override
  String requests_incoming_cart_body(
    String name,
    String platform,
    String cart,
    String gap,
  ) {
    return '$name wants to order together on $platform. Their cart is $cart and needs $gap more.';
  }

  @override
  String get requests_joined_group_toast => 'You joined the group';

  @override
  String match_together_total(String amount, String platform) {
    return 'Together $amount on $platform';
  }

  @override
  String match_member_cart(String amount) {
    return 'Cart $amount';
  }

  @override
  String get nav_home => 'Home';

  @override
  String get nav_nearby => 'Nearby';

  @override
  String get nav_profile => 'Profile';

  @override
  String home_greeting_morning(String name) {
    return 'Good morning, $name.';
  }

  @override
  String home_greeting_afternoon(String name) {
    return 'Good afternoon, $name.';
  }

  @override
  String home_greeting_evening(String name) {
    return 'Good evening, $name.';
  }

  @override
  String get home_greeting_name_fallback => 'there';

  @override
  String get home_savings_overline => 'Delivery fees saved';

  @override
  String home_savings_caption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Across $count pooled orders',
      one: 'Across 1 pooled order',
      zero: 'No pooled orders yet',
    );
    return '$_temp0';
  }

  @override
  String home_savings_semantic(String amount) {
    return 'Delivery fees saved: $amount';
  }

  @override
  String get profile_title => 'Your profile';

  @override
  String get profile_appearance_label => 'Appearance';

  @override
  String get profile_account_label => 'Account';

  @override
  String get profile_logout => 'Log out';

  @override
  String get nearby_request_ended_banner =>
      'Request ended. Still searching nearby…';

  @override
  String get nearby_request_ended_title => 'Looking for the next order';

  @override
  String get nearby_request_ended_body =>
      'We\'ll show neighbours here as soon as someone nearby posts.';

  @override
  String get nearby_request_ended_back => 'Back to Nearby';

  @override
  String get intent_sheet_item_aside => '1 item';

  @override
  String get intent_sheet_share_aside => 'Estimated amount';

  @override
  String group_title(String platform) {
    return '$platform group';
  }

  @override
  String group_members_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get group_status_host_needed => 'Pick a host to start';

  @override
  String get group_status_open => 'Settle payments, then the host orders';

  @override
  String get group_status_ordered => 'Ordered · waiting for delivery';

  @override
  String get group_become_host => 'I\'ll order';

  @override
  String get group_become_host_semantic =>
      'Become the host and place the order';

  @override
  String get group_close => 'Close group';

  @override
  String get group_close_confirm_title => 'Close this group?';

  @override
  String get group_close_confirm_body =>
      'Everyone leaves and the chat is deleted.';

  @override
  String get group_leave => 'Leave group';

  @override
  String get group_leave_confirm_title => 'Leave this group?';

  @override
  String get group_leave_confirm_body =>
      'If you already paid, ask the host to refund you outside the app.';

  @override
  String get group_leave_confirm_host_body =>
      'If anyone already paid you, refund them outside the app.';

  @override
  String get group_leave_ordered_blocked =>
      'You can\'t leave after the order is placed.';

  @override
  String get group_find_more => 'Find more people';

  @override
  String get group_full => 'Group is full (4 people)';

  @override
  String get group_host_label => 'Host';

  @override
  String get group_you_label => 'You';

  @override
  String get group_host_needed_title => 'No host yet';

  @override
  String group_host_needed_body(int minutes) {
    return 'Someone needs to place the order. The group closes in $minutes min without a host.';
  }

  @override
  String get group_host_left_title => 'The host left';

  @override
  String get group_deleted => 'This group has ended';

  @override
  String get group_items_title => 'Your items';

  @override
  String get group_items_add => 'Add item';

  @override
  String get group_items_name_label => 'Item name';

  @override
  String get group_items_quantity_label => 'Qty';

  @override
  String get group_items_amount_label => 'Price (optional)';

  @override
  String group_items_remove(String item) {
    return 'Remove $item';
  }

  @override
  String group_items_empty(String platform) {
    return 'Add what you want from $platform';
  }

  @override
  String get group_items_save => 'Save items';

  @override
  String get group_share_label => 'Your share';

  @override
  String get group_share_edit => 'Edit share';

  @override
  String get group_share_hint => 'What you\'ll pay the host for your items';

  @override
  String group_quantity_times(int quantity) {
    return '×$quantity';
  }

  @override
  String group_pay_title(String host) {
    return 'Pay $host';
  }

  @override
  String group_pay_amount(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return '₹$amountString';
  }

  @override
  String get group_pay_upi => 'Pay with UPI';

  @override
  String get group_pay_cash => 'Pay in cash';

  @override
  String group_pay_no_upi(String host) {
    return '$host has no UPI ID. Pay in cash at handover.';
  }

  @override
  String get group_pay_share_required => 'Add your items and share first';

  @override
  String get group_pay_did_it_go_through => 'Did your payment go through?';

  @override
  String get group_pay_yes_paid => 'Yes, I paid';

  @override
  String get group_pay_not_yet => 'Not yet';

  @override
  String get group_pay_fallback_title => 'Pay manually';

  @override
  String get group_pay_fallback_body =>
      'Copy the UPI ID and amount into any UPI app.';

  @override
  String get group_pay_copy_upi => 'Copy UPI ID';

  @override
  String get group_pay_copy_amount => 'Copy amount';

  @override
  String get group_pay_copied => 'Copied';

  @override
  String get group_payment_pending => 'Payment pending';

  @override
  String get group_payment_sent => 'Sent · waiting for host';

  @override
  String get group_payment_confirmed => 'Paid';

  @override
  String get group_payment_cash_proposed => 'Cash · waiting for host';

  @override
  String get group_payment_cash_agreed => 'Cash agreed';

  @override
  String get group_payment_never_claim =>
      'Only the host can confirm a payment.';

  @override
  String group_host_confirm_title(int amount, String name) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return 'Did you receive ₹$amountString from $name?';
  }

  @override
  String get group_host_confirm_yes => 'Yes, received';

  @override
  String get group_host_confirm_no => 'Not received';

  @override
  String get group_host_agree_cash => 'Agree to cash';

  @override
  String get group_host_reject_cash => 'Ask for UPI';

  @override
  String get group_host_remind => 'Remind';

  @override
  String get group_host_reminded => 'Reminder sent';

  @override
  String get group_host_remind_too_soon => 'You reminded them a moment ago';

  @override
  String get group_place_title => 'Place the order';

  @override
  String get group_place_items_to_add => 'Items to add';

  @override
  String group_place_open_app(String platform) {
    return 'Open $platform';
  }

  @override
  String get group_place_mark_placed => 'Mark order placed';

  @override
  String get group_place_not_ready => 'Waiting for payments and items';

  @override
  String get group_place_out_of_stock => 'Out of stock';

  @override
  String group_item_unavailable_title(String item) {
    return '$item is out of stock';
  }

  @override
  String get group_item_unavailable_body =>
      'Pick a replacement or leave. The host refunds you outside the app.';

  @override
  String get group_item_unavailable_replace => 'Choose a replacement';

  @override
  String group_system_refund_due(String name) {
    return '$name left after paying. Host, please refund them outside the app.';
  }

  @override
  String get group_ordered_title => 'Order placed';

  @override
  String get group_meeting_point_label => 'Meeting point';

  @override
  String get group_meeting_point_hint => 'A public place, e.g. hostel gate';

  @override
  String get group_meeting_point_set => 'Set meeting point';

  @override
  String get group_quick_on_my_way => 'On my way';

  @override
  String get group_quick_at_gate => 'I\'m at the gate';

  @override
  String get group_quick_arrived => 'Order arrived';

  @override
  String get group_mark_received => 'I got my items';

  @override
  String group_received_waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return 'Waiting for $_temp0 to mark received';
  }

  @override
  String get group_received_done => 'Received';

  @override
  String get group_chat_hint => 'Message the group…';

  @override
  String get group_chat_send => 'Send';

  @override
  String get group_chat_failed => 'Not sent. Tap to retry';

  @override
  String get group_chat_pending => 'Sending…';

  @override
  String get group_chat_empty => 'Say hi and agree who orders';

  @override
  String get group_chat_too_fast => 'Slow down a little';

  @override
  String get group_system_group_created =>
      'Group created. Pick a host and add your items.';

  @override
  String group_system_host_changed(String name) {
    return '$name is the host now';
  }

  @override
  String group_system_member_joined(String name) {
    return '$name joined';
  }

  @override
  String group_system_member_left(String name) {
    return '$name left';
  }

  @override
  String group_system_order_placed(String name) {
    return '$name placed the order';
  }

  @override
  String group_system_share_changed(String name) {
    return '$name changed their share. Check the split and settle any difference.';
  }

  @override
  String group_system_item_unavailable(String name) {
    return 'An item of $name\'s is out of stock';
  }

  @override
  String group_system_meeting_point_set(String label) {
    return 'Meeting point: $label';
  }

  @override
  String group_system_payment_confirmed(String name) {
    return '$name\'s payment is confirmed';
  }

  @override
  String group_system_refund_reminder(String name) {
    return '$name left after being paid. Ask them to refund you outside the app.';
  }

  @override
  String group_system_refund_item_unavailable(String name) {
    return '$name already paid. If they swap or drop the item, settle the difference outside the app.';
  }

  @override
  String get group_system_unknown => 'Group updated';

  @override
  String get group_error_not_settled => 'Every payment must be confirmed first';

  @override
  String get group_error_items_missing => 'Everyone needs to add their items';

  @override
  String get group_error_host_locked =>
      'Someone already paid this host, so the host can\'t change';

  @override
  String get group_error_generic => 'Something went wrong. Try again.';

  @override
  String get group_page_title => 'Order group';

  @override
  String get group_menu_semantic => 'More group options';

  @override
  String get group_step_host => 'Host';

  @override
  String get group_step_paid => 'Paid';

  @override
  String get group_step_ordered => 'Ordered';

  @override
  String get group_step_received => 'Received';

  @override
  String group_subtitle_hosting(int count, int max) {
    return 'You\'re hosting · $count of $max people';
  }

  @override
  String get group_split_overline => 'Order split';

  @override
  String group_split_count(int count, int max) {
    return '$count of $max';
  }

  @override
  String get group_role_joiner => 'Joiner';

  @override
  String group_member_detail(String role, String items) {
    return '$role · $items';
  }

  @override
  String get group_badge_unpaid => 'Unpaid';

  @override
  String get group_badge_sent => 'Sent';

  @override
  String get group_badge_paid => 'Paid';

  @override
  String get group_badge_cash => 'Cash';

  @override
  String group_cart_overline(String platform) {
    return 'Add to your $platform cart';
  }

  @override
  String group_cart_for(String name) {
    return 'for $name';
  }

  @override
  String get group_items_edit => 'Edit items';

  @override
  String get group_items_use_total => 'Use item total';

  @override
  String get group_items_name_invalid => 'Enter 1–60 characters';

  @override
  String get group_items_quantity_invalid => '1–99';

  @override
  String get group_items_amount_invalid => 'Whole rupees, up to 20000';

  @override
  String get group_items_limit => 'You can add up to 50 items';

  @override
  String get group_share_invalid => 'Enter ₹1 to ₹20,000';

  @override
  String group_share_auto(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return 'Total of your item prices: ₹$amountString';
  }

  @override
  String get group_meeting_point_none => 'No meeting point yet';

  @override
  String get group_meeting_point_note_label => 'Note (optional)';

  @override
  String get group_meeting_point_invalid => 'Enter 1–60 characters';

  @override
  String get group_save => 'Save';

  @override
  String group_pay_upi_cta(String host, int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return 'Pay $host ₹$amountString via UPI';
  }

  @override
  String get group_upi_note => 'Nearbae order';

  @override
  String group_place_ready(String platform) {
    return 'Everyone has paid. Place the order in $platform first.';
  }

  @override
  String group_place_open_failed(String platform) {
    return 'Couldn\'t open $platform';
  }

  @override
  String get group_find_more_posted => 'Looking for more people nearby';

  @override
  String get group_location_required => 'Turn on location to find more people';

  @override
  String get group_offline =>
      'You\'re offline. Try again when you\'re back online.';

  @override
  String get group_server_waking =>
      'The server is waking up. Try again in a moment.';

  @override
  String get group_handover_title => 'Your items';

  @override
  String group_handover_body(String host, String place) {
    return 'Pick them up from $host at $place. Mark them received after the handover.';
  }

  @override
  String group_handover_body_no_place(String host) {
    return 'Pick them up from $host. Mark them received after the handover.';
  }

  @override
  String get group_ended_completed => 'Order complete. Thanks for pooling!';

  @override
  String get group_ended_not_enough =>
      'Everyone else left, so the group closed.';

  @override
  String get group_ended_left => 'You left the group.';

  @override
  String get group_ended_home => 'Back to home';

  @override
  String get group_chat_load_older => 'Show earlier messages';

  @override
  String group_chat_sender_time(String name, String time) {
    return '$name · $time';
  }

  @override
  String group_member_actions_semantic(String name) {
    return 'Actions for $name';
  }

  @override
  String get group_mark_out_of_stock => 'Mark item out of stock';

  @override
  String get rating_title => 'Rate your order';

  @override
  String get rating_subtitle => 'How was ordering with them?';

  @override
  String get rating_thumbs_up => 'Good';

  @override
  String get rating_thumbs_down => 'Not good';

  @override
  String get rating_tag_paid_on_time => 'Paid on time';

  @override
  String get rating_tag_easy_handover => 'Easy handover';

  @override
  String get rating_tag_friendly => 'Friendly';

  @override
  String get rating_submit => 'Submit';

  @override
  String get rating_skip => 'Skip';

  @override
  String get rating_thanks => 'Thanks for rating';

  @override
  String get rating_expired => 'This rating has expired';

  @override
  String rating_semantic_member(String name) {
    return 'Rate $name';
  }

  @override
  String get orders_title => 'Order history';

  @override
  String get orders_empty => 'Your pooled orders will show up here';

  @override
  String orders_saved(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return 'Saved ₹$amountString';
  }

  @override
  String orders_with(String names) {
    return 'With $names';
  }

  @override
  String get orders_role_host => 'You ordered';

  @override
  String get orders_role_joiner => 'You joined';

  @override
  String orders_share(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return 'Your share ₹$amountString';
  }

  @override
  String orders_group_size(int count) {
    return '$count people';
  }

  @override
  String get group_open_active => 'Open your group';

  @override
  String get group_pay_already_paid => 'I\'ve already paid';

  @override
  String get group_pay_changed =>
      'The host or your share changed. Check who and how much to pay.';

  @override
  String get group_member_gone => 'That person has left the group';

  @override
  String get group_share_total_invalid =>
      'Your total can\'t be more than ₹20,000';

  @override
  String home_notifications_semantic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notifications, $count unread',
      one: 'Notifications, 1 unread',
      zero: 'Notifications',
    );
    return '$_temp0';
  }

  @override
  String get profile_notifications_row => 'Notification settings';

  @override
  String get inbox_title => 'Notifications';

  @override
  String get inbox_subtitle => 'Requests, payments and order updates.';

  @override
  String get inbox_empty_title => 'No notifications yet';

  @override
  String get inbox_empty_body =>
      'Requests, payments and order updates will show up here.';

  @override
  String get inbox_day_today => 'Today';

  @override
  String get inbox_day_yesterday => 'Yesterday';

  @override
  String get inbox_time_now => 'Just now';

  @override
  String inbox_time_minutes(int count) {
    return '$count min ago';
  }

  @override
  String get inbox_item_unread => 'Unread';

  @override
  String get notification_settings_title => 'Notifications';

  @override
  String get notification_settings_subtitle =>
      'Choose which updates you want to receive.';

  @override
  String get notification_settings_note =>
      'Updates you turn off still show in your notifications list.';

  @override
  String get inbox_load_more => 'Show more';

  @override
  String get report_person_gone =>
      'We couldn’t find that person. Their account may be gone.';

  @override
  String get common_open_failed => 'Couldn’t open the link.';

  @override
  String get profile_edit_title => 'Edit profile';

  @override
  String get profile_edit_subtitle =>
      'Hosts need a UPI ID so neighbours can pay their share.';

  @override
  String get profile_edit_upi_note =>
      'Your UPI ID is shown only to people in your order group.';

  @override
  String get profile_edit_save => 'Save changes';

  @override
  String get profile_edit_saved => 'Profile saved.';

  @override
  String get profile_edit_row_subtitle => 'Name, colour and UPI ID';

  @override
  String get profile_stat_saved => 'Fees saved';

  @override
  String get profile_stat_orders => 'Orders pooled';

  @override
  String get profile_stat_positive => 'Positive';

  @override
  String profile_stat_positive_value(int percent) {
    return '$percent%';
  }

  @override
  String get profile_stat_no_ratings_value => '–';

  @override
  String get profile_stat_no_ratings_semantic => 'No ratings yet';

  @override
  String get profile_section_preferences => 'Preferences';

  @override
  String get profile_section_about => 'Help and about';

  @override
  String get profile_notifications_row_subtitle =>
      'Nearby orders, requests and messages';

  @override
  String get profile_blocked_row_subtitle => 'Manage who can see you';

  @override
  String get profile_orders_row_subtitle => 'Your past pooled orders';

  @override
  String get profile_help_row_subtitle => 'Tips for safe handovers';

  @override
  String get profile_open_source_row_subtitle => 'Free and open source';

  @override
  String get profile_logout_row_subtitle => 'Sign out of this device';

  @override
  String get profile_delete_row => 'Delete account';

  @override
  String get profile_delete_row_subtitle => 'Permanently remove your data';

  @override
  String get blocked_title => 'Blocked users';

  @override
  String get blocked_subtitle =>
      'People you block can’t send you requests or see you in Nearby.';

  @override
  String get blocked_empty => 'No blocked users.';

  @override
  String get blocked_unblock => 'Unblock';

  @override
  String blocked_unblock_semantic(String name) {
    return 'Unblock $name';
  }

  @override
  String blocked_unblocked(String name) {
    return '$name is unblocked.';
  }

  @override
  String get report_title => 'Report or block';

  @override
  String report_intro(String name) {
    return 'Tell us what $name did. They won’t see your report.';
  }

  @override
  String get report_reason_label => 'Reason';

  @override
  String get report_reason_harassment => 'Harassment';

  @override
  String get report_reason_unsafe => 'Unsafe behaviour';

  @override
  String get report_reason_no_show => 'Didn’t show up';

  @override
  String get report_reason_payment => 'Payment issue';

  @override
  String get report_reason_fake => 'Fake profile';

  @override
  String get report_reason_underage => 'Under 18';

  @override
  String get report_reason_spam => 'Spam';

  @override
  String get report_reason_other => 'Other';

  @override
  String get report_reason_required => 'Choose a reason.';

  @override
  String get report_details_label => 'Optional details';

  @override
  String get report_details_hint => 'What happened?';

  @override
  String get report_block_note =>
      'Blocking hides both of you from each other in Nearby.';

  @override
  String get report_chat_note =>
      'The latest messages of your group chat are sent with the report.';

  @override
  String get report_submit => 'Send report';

  @override
  String report_block(String name) {
    return 'Block $name';
  }

  @override
  String get report_sent_title => 'Report sent';

  @override
  String get report_sent_body => 'Thanks for telling us. We’ll look into it.';

  @override
  String get report_already_title => 'Already reported';

  @override
  String report_already_body(String name) {
    return 'You’ve already reported $name. We’re looking into it.';
  }

  @override
  String get report_done => 'Done';

  @override
  String report_blocked(String name) {
    return '$name is blocked.';
  }

  @override
  String report_blocked_in_group(String name) {
    return '$name is blocked. You both stay in this group until it ends.';
  }

  @override
  String get report_pick_title => 'Who is it about?';

  @override
  String report_person_semantic(String name) {
    return 'Report or block $name';
  }

  @override
  String get delete_account_title => 'Delete your account?';

  @override
  String get delete_account_body =>
      'Your profile, ratings and order history will be permanently deleted. This can’t be undone.';

  @override
  String get delete_account_timing =>
      'Messages you sent and the rest of your data are erased within 7 days.';

  @override
  String get delete_account_active_group =>
      'You’re in an active order. Settle your payment with the group before you delete.';

  @override
  String get delete_account_name => 'Name';

  @override
  String get delete_account_saved => 'Fees saved';

  @override
  String get delete_account_keep => 'Keep my account';

  @override
  String get delete_account_confirm => 'Delete account';

  @override
  String get delete_account_dialog_title => 'Delete it for good?';

  @override
  String get delete_account_dialog_body =>
      'You’ll be signed out and your account can’t be restored.';

  @override
  String get delete_account_done => 'Your account was deleted.';

  @override
  String get help_title => 'Help & safety';

  @override
  String get help_heading => 'Stay safe when you share an order.';

  @override
  String get help_tip_meet_title => 'Meet in a public spot';

  @override
  String get help_tip_meet_body =>
      'Hand over at the gate, reception or a shop, not inside a room.';

  @override
  String get help_tip_pay_title => 'Pay only inside your group';

  @override
  String get help_tip_pay_body =>
      'Use the host’s UPI ID shown in the group. Nearbae never asks for a PIN, OTP or card details.';

  @override
  String get help_tip_privacy_title => 'Keep personal details private';

  @override
  String get help_tip_privacy_body =>
      'People only see your first name and a rough distance. Don’t share your room number in chat.';

  @override
  String get help_tip_report_title => 'Report or block anyone';

  @override
  String get help_tip_report_body =>
      'Use the menu in a group, on a request or on the rating screen.';

  @override
  String get help_emergency => 'In danger? Call 112 right away.';

  @override
  String get help_contact => 'Email support';

  @override
  String get help_contact_subject => 'Nearbae help';

  @override
  String help_no_mail_app(String email) {
    return 'No email app found. Write to $email.';
  }

  @override
  String get open_source_title => 'Open source';

  @override
  String get open_source_heading => 'Built in the open.';

  @override
  String get open_source_body =>
      'Nearbae is free and open source. Read the code, report a bug or send a fix.';

  @override
  String get open_source_github => 'View project on GitHub';

  @override
  String get open_source_github_subtitle => 'MIT licence';

  @override
  String get open_source_licences => 'Third-party licences';

  @override
  String get open_source_licences_subtitle => 'Packages Nearbae is built with';

  @override
  String get update_required_title => 'Time to update';

  @override
  String get update_required_body =>
      'This version of Nearbae no longer works. Update to keep sharing orders.';

  @override
  String get update_required_action => 'Update Nearbae';

  @override
  String get update_required_failed =>
      'Couldn’t open the Play Store. Search there for Nearbae.';

  @override
  String get suspended_title => 'Your account is suspended';

  @override
  String suspended_body(String email) {
    return 'You can’t use Nearbae for now. If you think this is a mistake, write to $email.';
  }

  @override
  String get suspended_subject => 'Suspended account';
}
