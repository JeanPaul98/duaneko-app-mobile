// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get ok => 'OK';

  @override
  String get error => 'Error';

  @override
  String get requiredField => 'Required field';

  @override
  String get invalidPhone => 'Invalid number';

  @override
  String get serverUnreachable =>
      'Unable to reach the server. Check your connection.';

  @override
  String get serverUnreachableRetry =>
      'Unable to reach the server. Please try again later.';

  @override
  String get connectionFailed => 'Connection failed';

  @override
  String get phone => 'Phone';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get retry => 'Retry';

  @override
  String get settings => 'Settings';

  @override
  String get edit => 'Edit';

  @override
  String get password => 'Password';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get validate => 'Confirm';

  @override
  String get navReport => 'Report';

  @override
  String get navNews => 'News';

  @override
  String get navProfile => 'Profile';

  @override
  String get searchCountry => 'Search a country or dial code';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get allCountries => 'All countries';

  @override
  String get noCountryFound => 'No country found';

  @override
  String get slide1Title => 'Report polluted areas in your city';

  @override
  String get slide1Text =>
      'Share a photo of an illegal dump or a blocked gutter in seconds, with its location.';

  @override
  String get slide2Title => 'Join clean-up actions';

  @override
  String get slide2Text => 'Get notified to join clean-up operations near you.';

  @override
  String get slide3Title => 'Earn rewards';

  @override
  String get slide3Text =>
      'Follow the sorting guidelines and get rewarded for your civic commitment.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get welcomeTitle => 'Welcome';

  @override
  String get welcomeSubtitle =>
      'Together, let\'s keep our city clean. Sign in or create an account to get started.';

  @override
  String get login => 'Sign in';

  @override
  String get createAccount => 'Create an account';

  @override
  String get signInTitle => 'Welcome back!';

  @override
  String get signInSubtitle => 'Sign in to follow your reports.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signInButton => 'Sign in';

  @override
  String get noAccountYet => 'No account yet?';

  @override
  String get signUpLink => 'Sign up';

  @override
  String get wrongCredentials => 'Incorrect phone number or password';

  @override
  String get genericError => 'Something went wrong, please try again.';

  @override
  String get signUpSubtitle =>
      'Join the community and take action for your city.';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get range2to30 => '2 to 30 characters';

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get min6 => 'At least 6 characters';

  @override
  String get max20 => '20 characters maximum';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsMismatch => 'Passwords do not match';

  @override
  String get createMyAccount => 'Create my account';

  @override
  String get alreadyRegistered => 'Already registered?';

  @override
  String get signUpFailedTitle => 'Sign-up failed';

  @override
  String get signUpSuccessTitle => 'Sign-up successful';

  @override
  String get signUpSuccessMessage =>
      'Your account has been created. Sign in to continue.';

  @override
  String get signUpFailed => 'Sign-up failed. Please try again.';

  @override
  String errorWithDetails(String details) {
    return 'Something went wrong ($details).';
  }

  @override
  String get errPhoneTaken => 'This phone number is already in use.';

  @override
  String get errEmailInvalid =>
      'The email address is invalid or already in use.';

  @override
  String get errPasswordRange =>
      'The password must be between 6 and 20 characters.';

  @override
  String get errFirstNameRange =>
      'The first name must be between 2 and 30 characters.';

  @override
  String get errLastNameRequired => 'The last name is required.';

  @override
  String get forgotTitle => 'Forgot password';

  @override
  String get forgotSubtitle =>
      'Enter your email address and we\'ll send you a code to reset your password.';

  @override
  String get sendCode => 'Send code';

  @override
  String get codeSentTitle => 'Code sent';

  @override
  String get codeSentMessage =>
      'If an account uses this address, a code has just been sent to it. It is valid for 15 minutes. Remember to check your spam folder.';

  @override
  String get codeTitle => 'Verification code';

  @override
  String get codeSubtitle =>
      'Enter the code you received by email to continue.';

  @override
  String get codeLabel => 'Code';

  @override
  String get invalidCodeTitle => 'Invalid code';

  @override
  String get newPasswordTitle => 'New password';

  @override
  String get newPasswordSubtitle =>
      'Choose a secure password for your account.';

  @override
  String get changePassword => 'Change password';

  @override
  String get resetFailedTitle => 'Failed';

  @override
  String get resetFailedMessage =>
      'The password could not be changed. The code may have expired.';

  @override
  String get resetSuccessTitle => 'Password changed';

  @override
  String get resetSuccessMessage =>
      'Your password has been changed. You can now sign in.';

  @override
  String get reportTitle => 'Report a problem';

  @override
  String get reportSubtitle => 'Help us keep the city clean in 4 steps.';

  @override
  String get stepPhoto => 'Photo';

  @override
  String get stepType => 'Type of problem';

  @override
  String get stepLocation => 'Location';

  @override
  String get stepDescription => 'Description';

  @override
  String get stepVisibility => 'Visibility';

  @override
  String get descriptionHint => 'Useful details, access, nearby landmark…';

  @override
  String get descriptionRequired => 'Add a short description.';

  @override
  String get sendReport => 'Send report';

  @override
  String get sending => 'Sending…';

  @override
  String get addPhoto => 'Add a photo';

  @override
  String get cameraOrGallery => 'Camera or gallery';

  @override
  String get photoRequired => 'A photo is required.';

  @override
  String get typeDumping => 'Illegal dumping';

  @override
  String get typeGutter => 'Blocked gutter';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get locSearching => 'Finding your position…';

  @override
  String get locSaved => 'Position saved';

  @override
  String locAccuracy(int meters) {
    return 'accuracy ~$meters m';
  }

  @override
  String get refreshPosition => 'Refresh position';

  @override
  String get locOffTitle => 'Location is turned off';

  @override
  String get locOffText => 'Turn on your phone\'s GPS.';

  @override
  String get locDeniedTitle => 'Location permission denied';

  @override
  String get locDeniedText => 'It is needed to locate the problem.';

  @override
  String get allow => 'Allow';

  @override
  String get locBlockedTitle => 'Location permission blocked';

  @override
  String get locBlockedText => 'Enable it in the app settings.';

  @override
  String get locNotFoundTitle => 'Position not found';

  @override
  String get locNotFoundText => 'Go outdoors and try again.';

  @override
  String get anonymous => 'Anonymous';

  @override
  String get myAccount => 'My account';

  @override
  String get visNeedLogin => 'Sign in to link the report to your account.';

  @override
  String get visAnonymous => 'Your identity is not linked to the report.';

  @override
  String get visAccount => 'The report will appear in \"my reports\".';

  @override
  String get reportSentTitle => 'Report sent';

  @override
  String get reportSentMessage => 'Thank you! Your report has been saved.';

  @override
  String reportReference(String reference) {
    return 'Reference: $reference';
  }

  @override
  String get accountInactive =>
      'This account is not active. Contact your administrator.';

  @override
  String get photoAccessError => 'Unable to access the camera or gallery.';

  @override
  String get gpsUnavailable =>
      'GPS position unavailable. Turn on location, then try again.';

  @override
  String get sessionExpired =>
      'Your session has expired. Sign in again or send the report anonymously.';

  @override
  String get photoTooHeavy => 'The photo is too large.';

  @override
  String sendFailed(String details) {
    return 'Failed to send the report ($details).';
  }

  @override
  String get sendError => 'An error occurred while sending the report.';

  @override
  String get newsTitle => 'News';

  @override
  String get newsSubtitle => 'The latest reports from the community.';

  @override
  String get loadError => 'Loading error. Retry';

  @override
  String get noReports => 'No reports yet.';

  @override
  String get reportGeneric => 'Report';

  @override
  String get statusReceived => 'Received';

  @override
  String get statusToQualify => 'Under review';

  @override
  String get statusAssigned => 'Assigned';

  @override
  String get statusClosed => 'Closed';

  @override
  String get historyTitle => 'Progress';

  @override
  String get stepSubtype => 'Specify the problem';

  @override
  String get subtypeRequired => 'Choose an option.';

  @override
  String get addPhotoOptional => 'Add a photo (optional)';

  @override
  String get dangerTitle => 'Immediate danger';

  @override
  String get dangerSubtitle => 'Someone could get hurt if nothing is done.';

  @override
  String get dangerEmergency =>
      'Is a life at risk? Call the emergency services first. This report does not alert them.';

  @override
  String get emailUpdates => 'Email updates on my reports';

  @override
  String get emailAddress => 'Email address';

  @override
  String get emailAdd => 'Add my email';

  @override
  String get emailConfirm => 'Confirm my email';

  @override
  String get emailWhy =>
      'We will send you a code to check that this address is yours.';

  @override
  String get emailCodeMissing => 'I didn’t get the code';

  @override
  String get emailCodeTooMany =>
      'Too many requests. Use the last code you received or try again later.';

  @override
  String get emailCodeWrong =>
      'Wrong or expired code. Check it or ask for a new one.';

  @override
  String get emailCodeSixDigits => 'The code has 6 digits.';

  @override
  String get emailConfirmed => 'Email address confirmed.';

  @override
  String emailCodeSentTo(String email) {
    return 'Enter the code sent to $email. Remember to check your spam folder.';
  }

  @override
  String get statusPending => 'Pending';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusDone => 'Resolved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get seeOnMap => 'View on map';

  @override
  String get noDescription => 'No description';

  @override
  String get mapTitle => 'Map';

  @override
  String get positionUnavailable => 'Position not available for this report.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get guest => 'Guest';

  @override
  String get statistics => 'Statistics';

  @override
  String get switchAccount => 'Switch account';

  @override
  String get logout => 'Log out';

  @override
  String get statsMine => 'My reports';

  @override
  String get statsSent => 'Sent';

  @override
  String get statsDone => 'Resolved';

  @override
  String get statsCommunity => 'Community';

  @override
  String get statsReports => 'Reports';

  @override
  String get statsLoadFailed => 'Unable to load statistics. Pull to retry.';

  @override
  String get fullName => 'Full name';

  @override
  String get suggestionsMore => 'See more';

  @override
  String get suggestionsTitle => 'Suggestions';

  @override
  String get suggestionsEmpty => 'No published suggestion yet.';

  @override
  String get suggestionsMine => 'My suggestions';

  @override
  String get suggestionsRules => 'Rules';

  @override
  String get suggestionNew => 'Suggest an idea';

  @override
  String get suggestionCommune => 'Municipality';

  @override
  String get suggestionTheme => 'Topic';

  @override
  String get suggestionTitle => 'Title';

  @override
  String get suggestionBody => 'Your idea';

  @override
  String get suggestionSend => 'Send';

  @override
  String get suggestionTooShort => 'Please write a few more words.';

  @override
  String get suggestionSupport => 'Support';

  @override
  String get suggestionSupported => 'Supported';

  @override
  String get suggestionResponse => 'Municipality\'s answer';

  @override
  String get suggestionPending => 'Waiting to be read by the municipality';

  @override
  String get suggestionPublished => 'Published';

  @override
  String get suggestionRejected => 'Rejected';

  @override
  String get suggestionSignIn => 'Sign in and confirm your email to take part.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get notificationsHint => 'Updates on your reports will appear here.';

  @override
  String get notificationsGuest => 'Sign in to follow your reports here.';

  @override
  String get pushUpdates => 'Notifications on this phone';

  @override
  String get smsUpdates => 'Text message when a report gets its answer';

  @override
  String get theme => 'Theme';

  @override
  String get chooseTheme => 'Choose theme';

  @override
  String get themeSystem => 'Automatic (system)';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get cancel => 'Cancel';

  @override
  String get navMissions => 'Missions';

  @override
  String get missionsEmpty => 'No missions right now.';

  @override
  String get missionsOffline => 'Offline: last known list.';

  @override
  String get missionToAccept => 'To accept';

  @override
  String get missionAccepted => 'Accepted';

  @override
  String get missionAccept => 'Accept mission';

  @override
  String get missionDecline => 'Decline';

  @override
  String get missionDeclineReason => 'Reason for declining';

  @override
  String get missionStart => 'Start work';

  @override
  String get missionComplete => 'Finish work';

  @override
  String get missionPhotosBefore => 'Photos before the work';

  @override
  String get missionPhotosAfter => 'Photos after the work';

  @override
  String get missionNote => 'Work done';

  @override
  String get missionMinutes => 'Time spent (minutes)';

  @override
  String get missionMaterials => 'Materials used';

  @override
  String get missionChecklist => 'Steps';

  @override
  String get missionDirections => 'Directions';

  @override
  String get missionWaiting => 'Waiting to be sent';

  @override
  String get missionProofMissing =>
      'Add a note and at least one photo taken after the work.';

  @override
  String get missionInvalidNumber => 'Invalid number';

  @override
  String get queueTitle => 'Waiting to be sent';

  @override
  String get queueEmpty => 'Everything has been sent.';

  @override
  String get queuePending => 'Will be sent when the network is back.';

  @override
  String get queueLogin =>
      'Sign in with the account that created it to send it.';

  @override
  String get queueFailed => 'Refused by the server';

  @override
  String get queueConflict => 'The mission has changed';

  @override
  String get queueFileMissing => 'A photo is missing from the phone.';

  @override
  String get queueDelete => 'Delete';

  @override
  String get queueDeleteConfirm => 'This item will be lost permanently.';

  @override
  String get savedOfflineTitle => 'Saved on your phone';

  @override
  String get savedOfflineMessage =>
      'No network right now. It will be sent automatically when you open the app with a connection.';

  @override
  String get draftRestored => 'Your draft has been restored.';

  @override
  String missionCost(String currency) {
    return 'Cost ($currency)';
  }

  @override
  String missionDue(String date) {
    return 'Due by $date';
  }

  @override
  String queueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items waiting to be sent',
      one: '1 item waiting to be sent',
    );
    return '$_temp0';
  }
}
