import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('en'),
  ];

  /// No description provided for @ok.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @error.
  ///
  /// In fr, this message translates to:
  /// **'Erreur'**
  String get error;

  /// No description provided for @requiredField.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get requiredField;

  /// No description provided for @invalidPhone.
  ///
  /// In fr, this message translates to:
  /// **'Numéro invalide'**
  String get invalidPhone;

  /// No description provided for @serverUnreachable.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre le serveur. Vérifiez votre connexion.'**
  String get serverUnreachable;

  /// No description provided for @serverUnreachableRetry.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre le serveur. Réessayez plus tard.'**
  String get serverUnreachableRetry;

  /// No description provided for @connectionFailed.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible'**
  String get connectionFailed;

  /// No description provided for @phone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phone;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la langue'**
  String get chooseLanguage;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settings;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In fr, this message translates to:
  /// **'nom@exemple.com'**
  String get emailHint;

  /// No description provided for @validate.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get validate;

  /// No description provided for @navReport.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get navReport;

  /// No description provided for @navNews.
  ///
  /// In fr, this message translates to:
  /// **'Actualités'**
  String get navNews;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @searchCountry.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un pays ou un indicatif'**
  String get searchCountry;

  /// No description provided for @suggestions.
  ///
  /// In fr, this message translates to:
  /// **'Suggestions'**
  String get suggestions;

  /// No description provided for @allCountries.
  ///
  /// In fr, this message translates to:
  /// **'Tous les pays'**
  String get allCountries;

  /// No description provided for @noCountryFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun pays trouvé'**
  String get noCountryFound;

  /// No description provided for @slide1Title.
  ///
  /// In fr, this message translates to:
  /// **'Signalez les zones polluées de votre ville'**
  String get slide1Title;

  /// No description provided for @slide1Text.
  ///
  /// In fr, this message translates to:
  /// **'Partagez en quelques secondes la photo d\'un dépôt sauvage ou d\'un caniveau bouché, avec sa position.'**
  String get slide1Text;

  /// No description provided for @slide2Title.
  ///
  /// In fr, this message translates to:
  /// **'Participez aux actions de nettoyage'**
  String get slide2Title;

  /// No description provided for @slide2Text.
  ///
  /// In fr, this message translates to:
  /// **'Recevez des notifications pour rejoindre les opérations de nettoyage près de chez vous.'**
  String get slide2Text;

  /// No description provided for @slide3Title.
  ///
  /// In fr, this message translates to:
  /// **'Gagnez des récompenses'**
  String get slide3Title;

  /// No description provided for @slide3Text.
  ///
  /// In fr, this message translates to:
  /// **'Respectez les consignes de tri et soyez récompensé pour votre engagement citoyen.'**
  String get slide3Text;

  /// No description provided for @skip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get getStarted;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ensemble, gardons notre ville propre. Connectez-vous ou créez un compte pour commencer.'**
  String get welcomeSubtitle;

  /// No description provided for @login.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get login;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @signInTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour !'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour suivre vos signalements.'**
  String get signInSubtitle;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @signInButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signInButton;

  /// No description provided for @noAccountYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get noAccountYet;

  /// No description provided for @signUpLink.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get signUpLink;

  /// No description provided for @wrongCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone ou mot de passe incorrect'**
  String get wrongCredentials;

  /// No description provided for @genericError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue, veuillez réessayer.'**
  String get genericError;

  /// No description provided for @signUpSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Rejoignez la communauté et agissez pour votre ville.'**
  String get signUpSubtitle;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get lastName;

  /// No description provided for @range2to30.
  ///
  /// In fr, this message translates to:
  /// **'2 à 30 caractères'**
  String get range2to30;

  /// No description provided for @invalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide'**
  String get invalidEmail;

  /// No description provided for @min6.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 6 caractères'**
  String get min6;

  /// No description provided for @max20.
  ///
  /// In fr, this message translates to:
  /// **'20 caractères maximum'**
  String get max20;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPassword;

  /// No description provided for @passwordsMismatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordsMismatch;

  /// No description provided for @createMyAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get createMyAccount;

  /// No description provided for @alreadyRegistered.
  ///
  /// In fr, this message translates to:
  /// **'Déjà inscrit ?'**
  String get alreadyRegistered;

  /// No description provided for @signUpFailedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Inscription impossible'**
  String get signUpFailedTitle;

  /// No description provided for @signUpSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Inscription réussie'**
  String get signUpSuccessTitle;

  /// No description provided for @signUpSuccessMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a bien été créé. Connectez-vous pour continuer.'**
  String get signUpSuccessMessage;

  /// No description provided for @signUpFailed.
  ///
  /// In fr, this message translates to:
  /// **'L\'inscription a échoué. Veuillez réessayer.'**
  String get signUpFailed;

  /// No description provided for @errorWithDetails.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue ({details}).'**
  String errorWithDetails(String details);

  /// No description provided for @errPhoneTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro de téléphone est déjà utilisé.'**
  String get errPhoneTaken;

  /// No description provided for @errEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'L\'adresse e-mail n\'est pas valide ou est déjà utilisée.'**
  String get errEmailInvalid;

  /// No description provided for @errPasswordRange.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir entre 6 et 20 caractères.'**
  String get errPasswordRange;

  /// No description provided for @errFirstNameRange.
  ///
  /// In fr, this message translates to:
  /// **'Le prénom doit contenir entre 2 et 30 caractères.'**
  String get errFirstNameRange;

  /// No description provided for @errLastNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est obligatoire.'**
  String get errLastNameRequired;

  /// No description provided for @forgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre adresse e-mail, nous vous enverrons un code pour réinitialiser votre mot de passe.'**
  String get forgotSubtitle;

  /// No description provided for @sendCode.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le code'**
  String get sendCode;

  /// No description provided for @codeSentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code envoyé'**
  String get codeSentTitle;

  /// No description provided for @codeSentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte utilise cette adresse, un code vient d’y être envoyé. Il est valable 15 minutes. Pensez à regarder dans les indésirables.'**
  String get codeSentMessage;

  /// No description provided for @codeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code de validation'**
  String get codeTitle;

  /// No description provided for @codeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code reçu par e-mail pour continuer.'**
  String get codeSubtitle;

  /// No description provided for @codeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @invalidCodeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Code invalide'**
  String get invalidCodeTitle;

  /// No description provided for @newPasswordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un mot de passe sécurisé pour votre compte.'**
  String get newPasswordSubtitle;

  /// No description provided for @changePassword.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get changePassword;

  /// No description provided for @resetFailedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Échec'**
  String get resetFailedTitle;

  /// No description provided for @resetFailedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe n\'a pas pu être changé. Le code a peut-être expiré.'**
  String get resetFailedMessage;

  /// No description provided for @resetSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe modifié'**
  String get resetSuccessTitle;

  /// No description provided for @resetSuccessMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre mot de passe a été changé. Vous pouvez vous connecter.'**
  String get resetSuccessMessage;

  /// No description provided for @reportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get reportTitle;

  /// No description provided for @reportSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Aidez-nous à garder la ville propre en 4 étapes.'**
  String get reportSubtitle;

  /// No description provided for @stepPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get stepPhoto;

  /// No description provided for @stepType.
  ///
  /// In fr, this message translates to:
  /// **'Type de problème'**
  String get stepType;

  /// No description provided for @stepLocation.
  ///
  /// In fr, this message translates to:
  /// **'Localisation'**
  String get stepLocation;

  /// No description provided for @stepDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get stepDescription;

  /// No description provided for @stepVisibility.
  ///
  /// In fr, this message translates to:
  /// **'Visibilité'**
  String get stepVisibility;

  /// No description provided for @descriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Détails utiles, accès, repère proche…'**
  String get descriptionHint;

  /// No description provided for @descriptionRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une courte description.'**
  String get descriptionRequired;

  /// No description provided for @sendReport.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le signalement'**
  String get sendReport;

  /// No description provided for @sending.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en cours…'**
  String get sending;

  /// No description provided for @addPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get addPhoto;

  /// No description provided for @cameraOrGallery.
  ///
  /// In fr, this message translates to:
  /// **'Appareil photo ou galerie'**
  String get cameraOrGallery;

  /// No description provided for @photoRequired.
  ///
  /// In fr, this message translates to:
  /// **'Une photo est obligatoire.'**
  String get photoRequired;

  /// No description provided for @typeDumping.
  ///
  /// In fr, this message translates to:
  /// **'Dépôt sauvage'**
  String get typeDumping;

  /// No description provided for @typeGutter.
  ///
  /// In fr, this message translates to:
  /// **'Caniveau bouché'**
  String get typeGutter;

  /// No description provided for @takePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get chooseFromGallery;

  /// No description provided for @removePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get removePhoto;

  /// No description provided for @locSearching.
  ///
  /// In fr, this message translates to:
  /// **'Recherche de votre position…'**
  String get locSearching;

  /// No description provided for @locSaved.
  ///
  /// In fr, this message translates to:
  /// **'Position enregistrée'**
  String get locSaved;

  /// No description provided for @locAccuracy.
  ///
  /// In fr, this message translates to:
  /// **'précision ~{meters} m'**
  String locAccuracy(int meters);

  /// No description provided for @refreshPosition.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser la position'**
  String get refreshPosition;

  /// No description provided for @locOffTitle.
  ///
  /// In fr, this message translates to:
  /// **'La localisation est désactivée'**
  String get locOffTitle;

  /// No description provided for @locOffText.
  ///
  /// In fr, this message translates to:
  /// **'Activez le GPS du téléphone.'**
  String get locOffText;

  /// No description provided for @locDeniedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autorisation de localisation refusée'**
  String get locDeniedTitle;

  /// No description provided for @locDeniedText.
  ///
  /// In fr, this message translates to:
  /// **'Elle est nécessaire pour situer le problème.'**
  String get locDeniedText;

  /// No description provided for @allow.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser'**
  String get allow;

  /// No description provided for @locBlockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autorisation de localisation bloquée'**
  String get locBlockedTitle;

  /// No description provided for @locBlockedText.
  ///
  /// In fr, this message translates to:
  /// **'Activez-la dans les réglages de l\'application.'**
  String get locBlockedText;

  /// No description provided for @locNotFoundTitle.
  ///
  /// In fr, this message translates to:
  /// **'Position introuvable'**
  String get locNotFoundTitle;

  /// No description provided for @locNotFoundText.
  ///
  /// In fr, this message translates to:
  /// **'Placez-vous en extérieur puis réessayez.'**
  String get locNotFoundText;

  /// No description provided for @anonymous.
  ///
  /// In fr, this message translates to:
  /// **'Anonyme'**
  String get anonymous;

  /// No description provided for @myAccount.
  ///
  /// In fr, this message translates to:
  /// **'Mon compte'**
  String get myAccount;

  /// No description provided for @visNeedLogin.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour associer le signalement à votre compte.'**
  String get visNeedLogin;

  /// No description provided for @visAnonymous.
  ///
  /// In fr, this message translates to:
  /// **'Votre identité n\'est pas liée au signalement.'**
  String get visAnonymous;

  /// No description provided for @visAccount.
  ///
  /// In fr, this message translates to:
  /// **'Le signalement apparaîtra dans « mes signalements ».'**
  String get visAccount;

  /// No description provided for @reportSentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Signalement envoyé'**
  String get reportSentTitle;

  /// No description provided for @reportSentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Votre signalement a bien été enregistré.'**
  String get reportSentMessage;

  /// No description provided for @reportReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence : {reference}'**
  String reportReference(String reference);

  /// No description provided for @accountInactive.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte n\'est pas actif. Contactez votre administrateur.'**
  String get accountInactive;

  /// No description provided for @photoAccessError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'accéder à l\'appareil photo ou à la galerie.'**
  String get photoAccessError;

  /// No description provided for @gpsUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Position GPS indisponible. Activez la localisation, puis réessayez.'**
  String get gpsUnavailable;

  /// No description provided for @sessionExpired.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré. Reconnectez-vous ou envoyez le signalement en anonyme.'**
  String get sessionExpired;

  /// No description provided for @photoTooHeavy.
  ///
  /// In fr, this message translates to:
  /// **'La photo est trop lourde.'**
  String get photoTooHeavy;

  /// No description provided for @sendFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec de l\'envoi du signalement ({details}).'**
  String sendFailed(String details);

  /// No description provided for @sendError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue lors de l\'envoi du signalement.'**
  String get sendError;

  /// No description provided for @newsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Actualités'**
  String get newsTitle;

  /// No description provided for @newsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Les derniers signalements de la communauté.'**
  String get newsSubtitle;

  /// No description provided for @loadError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de chargement. Réessayer'**
  String get loadError;

  /// No description provided for @noReports.
  ///
  /// In fr, this message translates to:
  /// **'Aucun signalement pour le moment.'**
  String get noReports;

  /// No description provided for @reportGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Signalement'**
  String get reportGeneric;

  /// No description provided for @statusReceived.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get statusReceived;

  /// No description provided for @statusToQualify.
  ///
  /// In fr, this message translates to:
  /// **'À qualifier'**
  String get statusToQualify;

  /// No description provided for @statusAssigned.
  ///
  /// In fr, this message translates to:
  /// **'Assigné'**
  String get statusAssigned;

  /// No description provided for @statusClosed.
  ///
  /// In fr, this message translates to:
  /// **'Fermé'**
  String get statusClosed;

  /// No description provided for @historyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivi du traitement'**
  String get historyTitle;

  /// No description provided for @stepSubtype.
  ///
  /// In fr, this message translates to:
  /// **'Précisez le problème'**
  String get stepSubtype;

  /// No description provided for @subtypeRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une option.'**
  String get subtypeRequired;

  /// No description provided for @addPhotoOptional.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo (facultatif)'**
  String get addPhotoOptional;

  /// No description provided for @dangerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Danger immédiat'**
  String get dangerTitle;

  /// No description provided for @dangerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Quelqu’un pourrait être blessé si rien n’est fait.'**
  String get dangerSubtitle;

  /// No description provided for @dangerEmergency.
  ///
  /// In fr, this message translates to:
  /// **'Une vie est en danger ? Appelez d’abord les services d’urgence. Ce signalement ne les prévient pas.'**
  String get dangerEmergency;

  /// No description provided for @emailUpdates.
  ///
  /// In fr, this message translates to:
  /// **'Suivi de mes signalements par e-mail'**
  String get emailUpdates;

  /// No description provided for @emailAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get emailAddress;

  /// No description provided for @emailAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter mon e-mail'**
  String get emailAdd;

  /// No description provided for @emailConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer mon e-mail'**
  String get emailConfirm;

  /// No description provided for @emailWhy.
  ///
  /// In fr, this message translates to:
  /// **'Nous vous enverrons un code pour vérifier que cette adresse est bien la vôtre.'**
  String get emailWhy;

  /// No description provided for @emailCodeMissing.
  ///
  /// In fr, this message translates to:
  /// **'Je n’ai pas reçu le code'**
  String get emailCodeMissing;

  /// No description provided for @emailCodeTooMany.
  ///
  /// In fr, this message translates to:
  /// **'Trop de demandes. Utilisez le dernier code reçu ou réessayez plus tard.'**
  String get emailCodeTooMany;

  /// No description provided for @emailCodeWrong.
  ///
  /// In fr, this message translates to:
  /// **'Code incorrect ou expiré. Vérifiez-le ou demandez-en un nouveau.'**
  String get emailCodeWrong;

  /// No description provided for @emailCodeSixDigits.
  ///
  /// In fr, this message translates to:
  /// **'Le code contient 6 chiffres.'**
  String get emailCodeSixDigits;

  /// No description provided for @emailConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail confirmée.'**
  String get emailConfirmed;

  /// No description provided for @emailCodeSentTo.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code envoyé à {email}. Pensez à regarder dans les indésirables.'**
  String emailCodeSentTo(String email);

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusPending;

  /// No description provided for @statusInProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statusInProgress;

  /// No description provided for @statusDone.
  ///
  /// In fr, this message translates to:
  /// **'Résolu'**
  String get statusDone;

  /// No description provided for @statusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Rejeté'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulé'**
  String get statusCancelled;

  /// No description provided for @seeOnMap.
  ///
  /// In fr, this message translates to:
  /// **'Voir sur la carte'**
  String get seeOnMap;

  /// No description provided for @noDescription.
  ///
  /// In fr, this message translates to:
  /// **'Aucune description'**
  String get noDescription;

  /// No description provided for @mapTitle.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get mapTitle;

  /// No description provided for @positionUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Position non disponible pour ce signalement.'**
  String get positionUnavailable;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @guest.
  ///
  /// In fr, this message translates to:
  /// **'Invité'**
  String get guest;

  /// No description provided for @statistics.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get statistics;

  /// No description provided for @switchAccount.
  ///
  /// In fr, this message translates to:
  /// **'Changer de compte'**
  String get switchAccount;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get logout;

  /// No description provided for @statsMine.
  ///
  /// In fr, this message translates to:
  /// **'Mes signalements'**
  String get statsMine;

  /// No description provided for @statsSent.
  ///
  /// In fr, this message translates to:
  /// **'Envoyés'**
  String get statsSent;

  /// No description provided for @statsDone.
  ///
  /// In fr, this message translates to:
  /// **'Résolus'**
  String get statsDone;

  /// No description provided for @statsCommunity.
  ///
  /// In fr, this message translates to:
  /// **'Communauté'**
  String get statsCommunity;

  /// No description provided for @statsReports.
  ///
  /// In fr, this message translates to:
  /// **'Signalements'**
  String get statsReports;

  /// No description provided for @statsLoadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les statistiques. Tirez pour réessayer.'**
  String get statsLoadFailed;

  /// No description provided for @fullName.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fullName;

  /// No description provided for @suggestionsMore.
  ///
  /// In fr, this message translates to:
  /// **'Voir plus'**
  String get suggestionsMore;

  /// No description provided for @suggestionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suggestions'**
  String get suggestionsTitle;

  /// No description provided for @suggestionsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune suggestion publiée pour le moment.'**
  String get suggestionsEmpty;

  /// No description provided for @suggestionsMine.
  ///
  /// In fr, this message translates to:
  /// **'Mes suggestions'**
  String get suggestionsMine;

  /// No description provided for @suggestionsRules.
  ///
  /// In fr, this message translates to:
  /// **'Règles'**
  String get suggestionsRules;

  /// No description provided for @suggestionNew.
  ///
  /// In fr, this message translates to:
  /// **'Proposer une idée'**
  String get suggestionNew;

  /// No description provided for @suggestionCommune.
  ///
  /// In fr, this message translates to:
  /// **'Commune'**
  String get suggestionCommune;

  /// No description provided for @suggestionTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get suggestionTheme;

  /// No description provided for @suggestionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get suggestionTitle;

  /// No description provided for @suggestionBody.
  ///
  /// In fr, this message translates to:
  /// **'Votre idée'**
  String get suggestionBody;

  /// No description provided for @suggestionSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get suggestionSend;

  /// No description provided for @suggestionTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez quelques mots de plus.'**
  String get suggestionTooShort;

  /// No description provided for @suggestionSupport.
  ///
  /// In fr, this message translates to:
  /// **'Soutenir'**
  String get suggestionSupport;

  /// No description provided for @suggestionSupported.
  ///
  /// In fr, this message translates to:
  /// **'Soutenue'**
  String get suggestionSupported;

  /// No description provided for @suggestionResponse.
  ///
  /// In fr, this message translates to:
  /// **'Réponse de la commune'**
  String get suggestionResponse;

  /// No description provided for @suggestionPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente de lecture par la commune'**
  String get suggestionPending;

  /// No description provided for @suggestionPublished.
  ///
  /// In fr, this message translates to:
  /// **'Publiée'**
  String get suggestionPublished;

  /// No description provided for @suggestionRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusée'**
  String get suggestionRejected;

  /// No description provided for @suggestionSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous et confirmez votre e-mail pour participer.'**
  String get suggestionSignIn;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @noNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get noNotifications;

  /// No description provided for @notificationsHint.
  ///
  /// In fr, this message translates to:
  /// **'Les avancées de vos signalements apparaîtront ici.'**
  String get notificationsHint;

  /// No description provided for @notificationsGuest.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour suivre vos signalements ici.'**
  String get notificationsGuest;

  /// No description provided for @pushUpdates.
  ///
  /// In fr, this message translates to:
  /// **'Notifications sur ce téléphone'**
  String get pushUpdates;

  /// No description provided for @smsUpdates.
  ///
  /// In fr, this message translates to:
  /// **'SMS quand un signalement reçoit sa réponse'**
  String get smsUpdates;

  /// No description provided for @theme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get theme;

  /// No description provided for @chooseTheme.
  ///
  /// In fr, this message translates to:
  /// **'Choisir le thème'**
  String get chooseTheme;

  /// No description provided for @themeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Automatique (système)'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @navMissions.
  ///
  /// In fr, this message translates to:
  /// **'Missions'**
  String get navMissions;

  /// No description provided for @missionsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune mission pour le moment.'**
  String get missionsEmpty;

  /// No description provided for @missionsOffline.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : dernière liste connue.'**
  String get missionsOffline;

  /// No description provided for @missionToAccept.
  ///
  /// In fr, this message translates to:
  /// **'À accepter'**
  String get missionToAccept;

  /// No description provided for @missionAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Acceptée'**
  String get missionAccepted;

  /// No description provided for @missionAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter la mission'**
  String get missionAccept;

  /// No description provided for @missionDecline.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get missionDecline;

  /// No description provided for @missionDeclineReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif du refus'**
  String get missionDeclineReason;

  /// No description provided for @missionStart.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer l\'intervention'**
  String get missionStart;

  /// No description provided for @missionComplete.
  ///
  /// In fr, this message translates to:
  /// **'Terminer l\'intervention'**
  String get missionComplete;

  /// No description provided for @missionPhotosBefore.
  ///
  /// In fr, this message translates to:
  /// **'Photos avant le travail'**
  String get missionPhotosBefore;

  /// No description provided for @missionPhotosAfter.
  ///
  /// In fr, this message translates to:
  /// **'Photos après le travail'**
  String get missionPhotosAfter;

  /// No description provided for @missionNote.
  ///
  /// In fr, this message translates to:
  /// **'Travail effectué'**
  String get missionNote;

  /// No description provided for @missionMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Temps passé (minutes)'**
  String get missionMinutes;

  /// No description provided for @missionMaterials.
  ///
  /// In fr, this message translates to:
  /// **'Matériel utilisé'**
  String get missionMaterials;

  /// No description provided for @missionChecklist.
  ///
  /// In fr, this message translates to:
  /// **'Étapes'**
  String get missionChecklist;

  /// No description provided for @missionDirections.
  ///
  /// In fr, this message translates to:
  /// **'Itinéraire'**
  String get missionDirections;

  /// No description provided for @missionWaiting.
  ///
  /// In fr, this message translates to:
  /// **'En attente d\'envoi'**
  String get missionWaiting;

  /// No description provided for @missionProofMissing.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une note et au moins une photo prise après le travail.'**
  String get missionProofMissing;

  /// No description provided for @missionInvalidNumber.
  ///
  /// In fr, this message translates to:
  /// **'Nombre invalide'**
  String get missionInvalidNumber;

  /// No description provided for @queueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Envois en attente'**
  String get queueTitle;

  /// No description provided for @queueEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Tout a été envoyé.'**
  String get queueEmpty;

  /// No description provided for @queuePending.
  ///
  /// In fr, this message translates to:
  /// **'Sera envoyé dès que le réseau revient.'**
  String get queuePending;

  /// No description provided for @queueLogin.
  ///
  /// In fr, this message translates to:
  /// **'Reconnectez-vous avec le compte qui l\'a créé pour l\'envoyer.'**
  String get queueLogin;

  /// No description provided for @queueFailed.
  ///
  /// In fr, this message translates to:
  /// **'Refusé par le serveur'**
  String get queueFailed;

  /// No description provided for @queueConflict.
  ///
  /// In fr, this message translates to:
  /// **'La mission a changé entre-temps'**
  String get queueConflict;

  /// No description provided for @queueFileMissing.
  ///
  /// In fr, this message translates to:
  /// **'Une photo est introuvable sur le téléphone.'**
  String get queueFileMissing;

  /// No description provided for @queueDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get queueDelete;

  /// No description provided for @queueDeleteConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Cet envoi sera perdu définitivement.'**
  String get queueDeleteConfirm;

  /// No description provided for @savedOfflineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré sur le téléphone'**
  String get savedOfflineTitle;

  /// No description provided for @savedOfflineMessage.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau pour le moment. L\'envoi se fera automatiquement quand vous ouvrirez l\'application avec une connexion.'**
  String get savedOfflineMessage;

  /// No description provided for @draftRestored.
  ///
  /// In fr, this message translates to:
  /// **'Votre brouillon a été retrouvé.'**
  String get draftRestored;

  /// No description provided for @missionCost.
  ///
  /// In fr, this message translates to:
  /// **'Coût ({currency})'**
  String missionCost(String currency);

  /// No description provided for @missionDue.
  ///
  /// In fr, this message translates to:
  /// **'À faire avant le {date}'**
  String missionDue(String date);

  /// No description provided for @queueCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 envoi en attente} other{{count} envois en attente}}'**
  String queueCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
