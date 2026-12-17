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
    return '₹$amount';
  }

  @override
  String nearby_free_delivery_gap(int amount) {
    return '₹$amount to go';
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
  String get group_placeholder_title => 'Your group';

  @override
  String get group_placeholder_body =>
      'Chat, payments and order tracking arrive in the next update.';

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
  String get profile_title => 'Profile';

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
}
