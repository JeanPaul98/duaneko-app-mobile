// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get ok => 'OK';

  @override
  String get error => 'Erreur';

  @override
  String get requiredField => 'Champ obligatoire';

  @override
  String get invalidPhone => 'Numéro invalide';

  @override
  String get serverUnreachable =>
      'Impossible de joindre le serveur. Vérifiez votre connexion.';

  @override
  String get serverUnreachableRetry =>
      'Impossible de joindre le serveur. Réessayez plus tard.';

  @override
  String get connectionFailed => 'Connexion impossible';

  @override
  String get phone => 'Téléphone';

  @override
  String get language => 'Langue';

  @override
  String get chooseLanguage => 'Choisir la langue';

  @override
  String get retry => 'Réessayer';

  @override
  String get settings => 'Réglages';

  @override
  String get edit => 'Modifier';

  @override
  String get password => 'Mot de passe';

  @override
  String get email => 'E-mail';

  @override
  String get emailHint => 'nom@exemple.com';

  @override
  String get validate => 'Valider';

  @override
  String get navReport => 'Signaler';

  @override
  String get navNews => 'Actualités';

  @override
  String get navProfile => 'Profil';

  @override
  String get searchCountry => 'Rechercher un pays ou un indicatif';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get allCountries => 'Tous les pays';

  @override
  String get noCountryFound => 'Aucun pays trouvé';

  @override
  String get slide1Title => 'Signalez les zones polluées de votre ville';

  @override
  String get slide1Text =>
      'Partagez en quelques secondes la photo d\'un dépôt sauvage ou d\'un caniveau bouché, avec sa position.';

  @override
  String get slide2Title => 'Participez aux actions de nettoyage';

  @override
  String get slide2Text =>
      'Recevez des notifications pour rejoindre les opérations de nettoyage près de chez vous.';

  @override
  String get slide3Title => 'Gagnez des récompenses';

  @override
  String get slide3Text =>
      'Respectez les consignes de tri et soyez récompensé pour votre engagement citoyen.';

  @override
  String get skip => 'Passer';

  @override
  String get next => 'Suivant';

  @override
  String get getStarted => 'Commencer';

  @override
  String get welcomeTitle => 'Bienvenue';

  @override
  String get welcomeSubtitle =>
      'Ensemble, gardons notre ville propre. Connectez-vous ou créez un compte pour commencer.';

  @override
  String get login => 'Connexion';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get signInTitle => 'Bon retour !';

  @override
  String get signInSubtitle => 'Connectez-vous pour suivre vos signalements.';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get signInButton => 'Se connecter';

  @override
  String get noAccountYet => 'Pas encore de compte ?';

  @override
  String get signUpLink => 'S\'inscrire';

  @override
  String get wrongCredentials => 'Téléphone ou mot de passe incorrect';

  @override
  String get genericError => 'Une erreur est survenue, veuillez réessayer.';

  @override
  String get signUpSubtitle =>
      'Rejoignez la communauté et agissez pour votre ville.';

  @override
  String get firstName => 'Prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get range2to30 => '2 à 30 caractères';

  @override
  String get invalidEmail => 'Adresse e-mail invalide';

  @override
  String get min6 => 'Au moins 6 caractères';

  @override
  String get max20 => '20 caractères maximum';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get passwordsMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get createMyAccount => 'Créer mon compte';

  @override
  String get alreadyRegistered => 'Déjà inscrit ?';

  @override
  String get signUpFailedTitle => 'Inscription impossible';

  @override
  String get signUpSuccessTitle => 'Inscription réussie';

  @override
  String get signUpSuccessMessage =>
      'Votre compte a bien été créé. Connectez-vous pour continuer.';

  @override
  String get signUpFailed => 'L\'inscription a échoué. Veuillez réessayer.';

  @override
  String errorWithDetails(String details) {
    return 'Une erreur est survenue ($details).';
  }

  @override
  String get errPhoneTaken => 'Ce numéro de téléphone est déjà utilisé.';

  @override
  String get errEmailInvalid =>
      'L\'adresse e-mail n\'est pas valide ou est déjà utilisée.';

  @override
  String get errPasswordRange =>
      'Le mot de passe doit contenir entre 6 et 20 caractères.';

  @override
  String get errFirstNameRange =>
      'Le prénom doit contenir entre 2 et 30 caractères.';

  @override
  String get errLastNameRequired => 'Le nom est obligatoire.';

  @override
  String get forgotTitle => 'Mot de passe oublié';

  @override
  String get forgotSubtitle =>
      'Saisissez votre adresse e-mail, nous vous enverrons un code pour réinitialiser votre mot de passe.';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get codeSentTitle => 'Code envoyé';

  @override
  String get codeSentMessage =>
      'Si un compte utilise cette adresse, un code vient d’y être envoyé. Il est valable 15 minutes. Pensez à regarder dans les indésirables.';

  @override
  String get codeTitle => 'Code de validation';

  @override
  String get codeSubtitle => 'Entrez le code reçu par e-mail pour continuer.';

  @override
  String get codeLabel => 'Code';

  @override
  String get invalidCodeTitle => 'Code invalide';

  @override
  String get newPasswordTitle => 'Nouveau mot de passe';

  @override
  String get newPasswordSubtitle =>
      'Choisissez un mot de passe sécurisé pour votre compte.';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get resetFailedTitle => 'Échec';

  @override
  String get resetFailedMessage =>
      'Le mot de passe n\'a pas pu être changé. Le code a peut-être expiré.';

  @override
  String get resetSuccessTitle => 'Mot de passe modifié';

  @override
  String get resetSuccessMessage =>
      'Votre mot de passe a été changé. Vous pouvez vous connecter.';

  @override
  String get reportTitle => 'Signaler un problème';

  @override
  String get reportSubtitle =>
      'Aidez-nous à garder la ville propre en 4 étapes.';

  @override
  String get stepPhoto => 'Photo';

  @override
  String get stepType => 'Type de problème';

  @override
  String get stepLocation => 'Localisation';

  @override
  String get stepDescription => 'Description';

  @override
  String get stepVisibility => 'Visibilité';

  @override
  String get descriptionHint => 'Détails utiles, accès, repère proche…';

  @override
  String get descriptionRequired => 'Ajoutez une courte description.';

  @override
  String get sendReport => 'Envoyer le signalement';

  @override
  String get sending => 'Envoi en cours…';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get cameraOrGallery => 'Appareil photo ou galerie';

  @override
  String get photoRequired => 'Une photo est obligatoire.';

  @override
  String get typeDumping => 'Dépôt sauvage';

  @override
  String get typeGutter => 'Caniveau bouché';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String get removePhoto => 'Retirer la photo';

  @override
  String get locSearching => 'Recherche de votre position…';

  @override
  String get locSaved => 'Position enregistrée';

  @override
  String locAccuracy(int meters) {
    return 'précision ~$meters m';
  }

  @override
  String get refreshPosition => 'Actualiser la position';

  @override
  String get locOffTitle => 'La localisation est désactivée';

  @override
  String get locOffText => 'Activez le GPS du téléphone.';

  @override
  String get locDeniedTitle => 'Autorisation de localisation refusée';

  @override
  String get locDeniedText => 'Elle est nécessaire pour situer le problème.';

  @override
  String get allow => 'Autoriser';

  @override
  String get locBlockedTitle => 'Autorisation de localisation bloquée';

  @override
  String get locBlockedText =>
      'Activez-la dans les réglages de l\'application.';

  @override
  String get locNotFoundTitle => 'Position introuvable';

  @override
  String get locNotFoundText => 'Placez-vous en extérieur puis réessayez.';

  @override
  String get anonymous => 'Anonyme';

  @override
  String get myAccount => 'Mon compte';

  @override
  String get visNeedLogin =>
      'Connectez-vous pour associer le signalement à votre compte.';

  @override
  String get visAnonymous => 'Votre identité n\'est pas liée au signalement.';

  @override
  String get visAccount =>
      'Le signalement apparaîtra dans « mes signalements ».';

  @override
  String get reportSentTitle => 'Signalement envoyé';

  @override
  String get reportSentMessage =>
      'Merci ! Votre signalement a bien été enregistré.';

  @override
  String reportReference(String reference) {
    return 'Référence : $reference';
  }

  @override
  String get accountInactive =>
      'Ce compte n\'est pas actif. Contactez votre administrateur.';

  @override
  String get photoAccessError =>
      'Impossible d\'accéder à l\'appareil photo ou à la galerie.';

  @override
  String get gpsUnavailable =>
      'Position GPS indisponible. Activez la localisation, puis réessayez.';

  @override
  String get sessionExpired =>
      'Votre session a expiré. Reconnectez-vous ou envoyez le signalement en anonyme.';

  @override
  String get photoTooHeavy => 'La photo est trop lourde.';

  @override
  String sendFailed(String details) {
    return 'Échec de l\'envoi du signalement ($details).';
  }

  @override
  String get sendError =>
      'Une erreur est survenue lors de l\'envoi du signalement.';

  @override
  String get newsTitle => 'Actualités';

  @override
  String get newsSubtitle => 'Les derniers signalements de la communauté.';

  @override
  String get loadError => 'Erreur de chargement. Réessayer';

  @override
  String get noReports => 'Aucun signalement pour le moment.';

  @override
  String get reportGeneric => 'Signalement';

  @override
  String get statusReceived => 'Reçu';

  @override
  String get statusToQualify => 'À qualifier';

  @override
  String get statusAssigned => 'Assigné';

  @override
  String get statusClosed => 'Fermé';

  @override
  String get historyTitle => 'Suivi du traitement';

  @override
  String get stepSubtype => 'Précisez le problème';

  @override
  String get subtypeRequired => 'Choisissez une option.';

  @override
  String get addPhotoOptional => 'Ajouter une photo (facultatif)';

  @override
  String get dangerTitle => 'Danger immédiat';

  @override
  String get dangerSubtitle =>
      'Quelqu’un pourrait être blessé si rien n’est fait.';

  @override
  String get dangerEmergency =>
      'Une vie est en danger ? Appelez d’abord les services d’urgence. Ce signalement ne les prévient pas.';

  @override
  String get emailUpdates => 'Suivi de mes signalements par e-mail';

  @override
  String get emailAddress => 'Adresse e-mail';

  @override
  String get emailAdd => 'Ajouter mon e-mail';

  @override
  String get emailConfirm => 'Confirmer mon e-mail';

  @override
  String get emailWhy =>
      'Nous vous enverrons un code pour vérifier que cette adresse est bien la vôtre.';

  @override
  String get emailCodeMissing => 'Je n’ai pas reçu le code';

  @override
  String get emailCodeTooMany =>
      'Trop de demandes. Utilisez le dernier code reçu ou réessayez plus tard.';

  @override
  String get emailCodeWrong =>
      'Code incorrect ou expiré. Vérifiez-le ou demandez-en un nouveau.';

  @override
  String get emailCodeSixDigits => 'Le code contient 6 chiffres.';

  @override
  String get emailConfirmed => 'Adresse e-mail confirmée.';

  @override
  String emailCodeSentTo(String email) {
    return 'Entrez le code envoyé à $email. Pensez à regarder dans les indésirables.';
  }

  @override
  String get statusPending => 'En attente';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusDone => 'Résolu';

  @override
  String get statusRejected => 'Rejeté';

  @override
  String get statusCancelled => 'Annulé';

  @override
  String get seeOnMap => 'Voir sur la carte';

  @override
  String get noDescription => 'Aucune description';

  @override
  String get mapTitle => 'Carte';

  @override
  String get positionUnavailable =>
      'Position non disponible pour ce signalement.';

  @override
  String get profileTitle => 'Profil';

  @override
  String get guest => 'Invité';

  @override
  String get statistics => 'Statistiques';

  @override
  String get switchAccount => 'Changer de compte';

  @override
  String get logout => 'Déconnexion';

  @override
  String get statsMine => 'Mes signalements';

  @override
  String get statsSent => 'Envoyés';

  @override
  String get statsDone => 'Résolus';

  @override
  String get statsCommunity => 'Communauté';

  @override
  String get statsReports => 'Signalements';

  @override
  String get statsLoadFailed =>
      'Impossible de charger les statistiques. Tirez pour réessayer.';

  @override
  String get fullName => 'Nom complet';

  @override
  String get suggestionsMore => 'Voir plus';

  @override
  String get suggestionsTitle => 'Suggestions';

  @override
  String get suggestionsEmpty => 'Aucune suggestion publiée pour le moment.';

  @override
  String get suggestionsMine => 'Mes suggestions';

  @override
  String get suggestionsRules => 'Règles';

  @override
  String get suggestionNew => 'Proposer une idée';

  @override
  String get suggestionCommune => 'Commune';

  @override
  String get suggestionTheme => 'Thème';

  @override
  String get suggestionTitle => 'Titre';

  @override
  String get suggestionBody => 'Votre idée';

  @override
  String get suggestionSend => 'Envoyer';

  @override
  String get suggestionTooShort => 'Écrivez quelques mots de plus.';

  @override
  String get suggestionSupport => 'Soutenir';

  @override
  String get suggestionSupported => 'Soutenue';

  @override
  String get suggestionResponse => 'Réponse de la commune';

  @override
  String get suggestionPending => 'En attente de lecture par la commune';

  @override
  String get suggestionPublished => 'Publiée';

  @override
  String get suggestionRejected => 'Refusée';

  @override
  String get suggestionSignIn =>
      'Connectez-vous et confirmez votre e-mail pour participer.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotifications => 'Aucune notification';

  @override
  String get notificationsHint =>
      'Les avancées de vos signalements apparaîtront ici.';

  @override
  String get notificationsGuest =>
      'Connectez-vous pour suivre vos signalements ici.';

  @override
  String get pushUpdates => 'Notifications sur ce téléphone';

  @override
  String get smsUpdates => 'SMS quand un signalement reçoit sa réponse';

  @override
  String get theme => 'Thème';

  @override
  String get chooseTheme => 'Choisir le thème';

  @override
  String get themeSystem => 'Automatique (système)';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get cancel => 'Annuler';

  @override
  String get navMissions => 'Missions';

  @override
  String get missionsEmpty => 'Aucune mission pour le moment.';

  @override
  String get missionsOffline => 'Hors ligne : dernière liste connue.';

  @override
  String get missionToAccept => 'À accepter';

  @override
  String get missionAccepted => 'Acceptée';

  @override
  String get missionAccept => 'Accepter la mission';

  @override
  String get missionDecline => 'Refuser';

  @override
  String get missionDeclineReason => 'Motif du refus';

  @override
  String get missionStart => 'Démarrer l\'intervention';

  @override
  String get missionComplete => 'Terminer l\'intervention';

  @override
  String get missionPhotosBefore => 'Photos avant le travail';

  @override
  String get missionPhotosAfter => 'Photos après le travail';

  @override
  String get missionNote => 'Travail effectué';

  @override
  String get missionMinutes => 'Temps passé (minutes)';

  @override
  String get missionMaterials => 'Matériel utilisé';

  @override
  String get missionChecklist => 'Étapes';

  @override
  String get missionDirections => 'Itinéraire';

  @override
  String get missionWaiting => 'En attente d\'envoi';

  @override
  String get missionProofMissing =>
      'Ajoutez une note et au moins une photo prise après le travail.';

  @override
  String get missionInvalidNumber => 'Nombre invalide';

  @override
  String get queueTitle => 'Envois en attente';

  @override
  String get queueEmpty => 'Tout a été envoyé.';

  @override
  String get queuePending => 'Sera envoyé dès que le réseau revient.';

  @override
  String get queueLogin =>
      'Reconnectez-vous avec le compte qui l\'a créé pour l\'envoyer.';

  @override
  String get queueFailed => 'Refusé par le serveur';

  @override
  String get queueConflict => 'La mission a changé entre-temps';

  @override
  String get queueFileMissing => 'Une photo est introuvable sur le téléphone.';

  @override
  String get queueDelete => 'Supprimer';

  @override
  String get queueDeleteConfirm => 'Cet envoi sera perdu définitivement.';

  @override
  String get savedOfflineTitle => 'Enregistré sur le téléphone';

  @override
  String get savedOfflineMessage =>
      'Pas de réseau pour le moment. L\'envoi se fera automatiquement quand vous ouvrirez l\'application avec une connexion.';

  @override
  String get draftRestored => 'Votre brouillon a été retrouvé.';

  @override
  String missionCost(String currency) {
    return 'Coût ($currency)';
  }

  @override
  String missionDue(String date) {
    return 'À faire avant le $date';
  }

  @override
  String queueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count envois en attente',
      one: '1 envoi en attente',
    );
    return '$_temp0';
  }
}
