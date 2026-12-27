// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Oboje';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabLists => 'Listes';

  @override
  String get tabFinance => 'Argent';

  @override
  String get tabCalendar => 'Agenda';

  @override
  String get emptyHomeTitle => 'Tout est prêt';

  @override
  String get emptyHomeBody =>
      'Ajoute une liste, une dépense ou une date avec le bouton +.';

  @override
  String get quickAddTitle => 'Ajouter';

  @override
  String get quickAddExpense => 'Dépense';

  @override
  String get quickAddExpenseHint => 'Montant, catégorie, qui a payé';

  @override
  String get quickAddListItem => 'Article';

  @override
  String get quickAddListItemHint => 'Dans l’une de tes listes';

  @override
  String get quickAddEvent => 'Événement';

  @override
  String get quickAddEventHint => 'Date, heure, épinglage en option';

  @override
  String get emptyListsTitle => 'Aucune liste pour l’instant';

  @override
  String get emptyListsBody =>
      'Crée-en une, elle apparaîtra aussi sur l’autre téléphone.';

  @override
  String get emptyListsBodySolo => 'Crée-en une et commence à cocher.';

  @override
  String get emptyListsAction => 'Nouvelle liste';

  @override
  String get listsTitle => 'Listes';

  @override
  String get newList => 'Nouvelle liste';

  @override
  String get listName => 'Nom de la liste';

  @override
  String get listTypeLabel => 'Type';

  @override
  String get listTypeSimple => 'Simple';

  @override
  String get listTypeSimpleHint => 'Checklist rapide';

  @override
  String get listTypeComplex => 'Détaillée';

  @override
  String get listTypeComplexHint => 'Notes, photos, coût, échéances';

  @override
  String get templateStartFrom => 'Partir d’un modèle';

  @override
  String templateItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0';
  }

  @override
  String get templateGroceries => 'Courses de la semaine';

  @override
  String get templateGroceriesItems =>
      'Lait|Pain|Œufs|Fruits|Légumes|Café|Pâtes|Fromage|Papier toilette';

  @override
  String get templateTrip => 'Valise de voyage';

  @override
  String get templateTripItems =>
      'Passeports|Chargeurs|Brosses à dents|Médicaments|Lunettes de soleil|Maillots de bain|Adaptateur de prise|En-cas pour la route|De quoi lire';

  @override
  String get templateHosting => 'Dîner avec des invités';

  @override
  String get templateHostingItems =>
      'Prévoir le menu|Boissons|Apéritif|Glaçons|Ranger le salon|Chaises en plus|Playlist|Bougies';

  @override
  String get templateGifts => 'Idées cadeaux';

  @override
  String get templateGiftsItems =>
      'Un livre qui lui plairait|Places de concert ou de théâtre|Quelque chose de douillet à porter|Une sortie à deux|Quelque chose pour la maison|Une carte écrite à la main';

  @override
  String get templateMoving => 'Déménagement';

  @override
  String get templateMovingItems =>
      'Réserver les déménageurs|Cartons et scotch|Étiqueter chaque carton|Changer d’adresse|Transférer internet|Relever les compteurs|Nettoyer l’ancien logement|Rendre les clés';

  @override
  String get templateCleaning => 'Grand ménage de printemps';

  @override
  String get templateCleaningItems =>
      'Fenêtres|Frigo|Four|Armoires|Sous les lits|Balcon|Rideaux|Carrelage de la salle de bain';

  @override
  String get create => 'Créer';

  @override
  String itemsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restants',
      many: '$count restants',
      one: '1 restant',
      zero: 'Tout est fait',
    );
    return '$_temp0';
  }

  @override
  String itemsDone(int done, int total) {
    return '$done sur $total faits';
  }

  @override
  String estimatedSuffix(String amount) {
    return 'env. $amount';
  }

  @override
  String get listDeleted => 'Liste supprimée';

  @override
  String get undo => 'Annuler';

  @override
  String get addItem => 'Ajouter un article';

  @override
  String get doneSection => 'Terminés';

  @override
  String sharedWith(String name) {
    return 'avec $name';
  }

  @override
  String get sharedWithPartner => 'à deux';

  @override
  String get renameList => 'Renommer la liste';

  @override
  String get deleteList => 'Supprimer la liste';

  @override
  String deleteListConfirm(String name) {
    return 'Supprimer « $name » ? Cette action est irréversible.';
  }

  @override
  String get itemDeleted => 'Article supprimé';

  @override
  String get photos => 'Photos';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromLibrary => 'Choisir dans la photothèque';

  @override
  String get removePhoto => 'Supprimer la photo';

  @override
  String dueLabel(String date) {
    return 'échéance : $date';
  }

  @override
  String get emptyFinanceTitle => 'Aucune dépense ce mois-ci';

  @override
  String get emptyFinanceBody =>
      'Appuie sur + pour en ajouter une en trois secondes.';

  @override
  String get emptyFinanceAction => 'Ajouter une dépense';

  @override
  String get emptyCalendarTitle => 'Rien de prévu';

  @override
  String get emptyCalendarBody => 'Ajoute une date à ne pas oublier à deux.';

  @override
  String get emptyCalendarBodySolo => 'Ajoute une date à ne pas oublier.';

  @override
  String get emptyCalendarAction => 'Nouvel événement';

  @override
  String get syncWaiting => 'En attente de synchronisation';

  @override
  String get syncError =>
      'Certaines modifications n’ont pas pu être enregistrées. Nous continuons d’essayer.';

  @override
  String get offlineBar =>
      'Hors ligne · les modifications seront synchronisées plus tard';

  @override
  String get welcomeTagline =>
      'La productivité à deux. Listes, argent et projets au même endroit.';

  @override
  String get continueWithApple => 'Continuer avec Apple';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get continueWithEmail => 'Continuer avec un e-mail';

  @override
  String get termsCaptionLead => 'En continuant, tu acceptes les ';

  @override
  String get termsCaptionTerms => 'Conditions d’utilisation';

  @override
  String get termsCaptionJoin => ' et la ';

  @override
  String get termsCaptionPrivacy => 'Politique de confidentialité';

  @override
  String get termsCaptionEnd => '.';

  @override
  String get legalLinkFailed => 'Impossible d’ouvrir la page. Réessaie.';

  @override
  String get emailAuthTitle => 'E-mail';

  @override
  String get emailAuthSubtitle =>
      'Connexion, ou création d’un compte pour vous deux.';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signUp => 'S’inscrire';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get emailHint => 'E-mail';

  @override
  String get passwordHint => 'Mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get resetEmailSent => 'Vérifie ta boîte de réception.';

  @override
  String get invalidEmail => 'Saisis un e-mail valide';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit contenir au moins 8 caractères';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get profileSetupTitle => 'Configure ton profil';

  @override
  String get profileSetupNameHint => 'Ton prénom';

  @override
  String get profilePhotoChange => 'Changer la photo';

  @override
  String get profilePhotoRemove => 'Supprimer la photo';

  @override
  String get profileNameRequired => 'Saisis ton prénom';

  @override
  String get genericError => 'Un problème est survenu. Réessaie.';

  @override
  String get pairingTitle => 'Invite ton partenaire';

  @override
  String get pairingInviteSubtitle =>
      'Partage ce code avec ton partenaire. Dès qu’il est saisi, vous voyez tous les deux tout ce qui est ici. Il est valable 24 heures.';

  @override
  String pairingExpiresCaption(String date) {
    return 'Expire : $date';
  }

  @override
  String get pairingNewCode => 'Expiré. Obtenir un nouveau code';

  @override
  String get pairingShareInvite => 'Partager l’invitation';

  @override
  String get pairingCopyCode => 'Copier le code';

  @override
  String pairingInviteMessage(String appName, String code) {
    return 'Rejoins-moi sur $appName ! Télécharge l’app ici : https://oboje.app/get\nPuis choisis « J’ai un code » et saisis $code.';
  }

  @override
  String get pairingCodeCopied => 'Code copié';

  @override
  String get pairingHaveCode => 'J’ai un code';

  @override
  String get pairingShowMyCode => 'Afficher mon code';

  @override
  String get pairingContinueSolo => 'Continuer sans partenaire';

  @override
  String get pairingCurrencyPickerTitle => 'Choisir la devise';

  @override
  String get currencyPickerSearchHint => 'Rechercher par code, nom ou symbole';

  @override
  String get currencyPickerCommon => 'Courantes';

  @override
  String get currencyPickerAll => 'Toutes les devises';

  @override
  String get currencyPickerNoResults => 'Aucune devise trouvée';

  @override
  String get pairingEnterSubtitle =>
      'Saisis le code à 6 caractères qu’on t’a partagé.';

  @override
  String get pairingConnect => 'Connecter';

  @override
  String get pairingInvalidCode => 'Ce code n’est pas valide';

  @override
  String get pairingExpired => 'Ce code a expiré';

  @override
  String get pairingOwnCode => 'C’est ton propre code';

  @override
  String get pairingAlreadyPaired => 'Une connexion existe déjà';

  @override
  String get pairingCurrencyMismatch =>
      'Ton espace et celui de ton partenaire utilisent des devises différentes : ton argent ne peut pas passer. Tu peux repartir de zéro.';

  @override
  String get pairingSyncIncomplete =>
      'Tes modifications n’ont pas pu être envoyées. Vérifie ta connexion et réessaie.';

  @override
  String get pairingUnknownError => 'Un problème est survenu. Réessaie.';

  @override
  String get guestStart => 'Commencer sans compte';

  @override
  String get guestOrSignIn => 'ou connecte-toi';

  @override
  String get guestAccountTitle => 'Crée ton compte';

  @override
  String get guestAccountBodyInvite =>
      'Il te faut un compte pour inviter quelqu’un. Tes listes, ton argent et tes dates te suivent.';

  @override
  String get guestAccountBodyPlus =>
      'Il te faut un compte pour Oboje Plus. Tes listes, ton argent et tes dates te suivent.';

  @override
  String get guestAccountBodySettings =>
      'Tes listes, ton argent et tes dates te suivent et restent en sécurité si tu perds ce téléphone.';

  @override
  String get guestDataTitle => 'Ajouter ce que tu as saisi sur ce téléphone ?';

  @override
  String get guestDataBody =>
      'Ce compte a déjà un espace. Nous pouvons y ajouter tes listes, ton argent et tes dates. Tout le monde dans cet espace les verra.';

  @override
  String guestDataMoneyStays(String currency) {
    return 'Tes dépenses et revenus ne peuvent pas être ajoutés, car cet espace utilise $currency. Ils seront supprimés.';
  }

  @override
  String get guestDataBring => 'Les ajouter';

  @override
  String get guestDataLeave => 'Les supprimer';

  @override
  String get guestDataLeaveConfirmBody =>
      'Ce que tu as saisi sur ce téléphone avant de te connecter sera supprimé. Cette action est irréversible.';

  @override
  String get settingsGuestTitle => 'Pas encore de compte';

  @override
  String get settingsGuestHint =>
      'Tout est uniquement sur ce téléphone. Crée un compte pour le mettre en sécurité et le partager.';

  @override
  String get settingsGuestAccount => 'Créer un compte ou se connecter';

  @override
  String get settingsGuestErase => 'Tout supprimer sur ce téléphone';

  @override
  String get settingsGuestEraseTitle => 'Tout supprimer ?';

  @override
  String get settingsGuestEraseBody =>
      'Tes listes, ton argent et tes dates seront supprimés de ce téléphone. Il n’en existe aucune copie ailleurs.';

  @override
  String get settingsGuestEraseConfirm => 'Supprimer';

  @override
  String get bringDataTitle =>
      'Apporter tes listes, ton argent et tes dates dans l’espace partagé ?';

  @override
  String get bringDataBody =>
      'Tout ce que tu as ajouté de ton côté passe dans l’espace partagé, et vous le voyez tous les deux. Ou repars de zéro : tes listes, ton argent et tes dates sont mis de côté et reviennent si vous vous déconnectez un jour.';

  @override
  String get bringDataBring => 'Tout apporter';

  @override
  String get bringDataFresh => 'Repartir de zéro';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsProfileSection => 'PROFIL';

  @override
  String get settingsPartnerSection => 'PARTENAIRE';

  @override
  String get settingsInvitePartner => 'Invite ton partenaire';

  @override
  String get settingsInvitePartnerHint =>
      'Partage un code pour planifier à deux';

  @override
  String get settingsPartnershipSection => 'DUO';

  @override
  String get settingsSpaceSection => 'TON ESPACE';

  @override
  String get settingsAccountSection => 'COMPTE';

  @override
  String get settingsAppearanceSection => 'APPARENCE';

  @override
  String get settingsLegalSection => 'LÉGAL';

  @override
  String get settingsTerms => 'Conditions d’utilisation';

  @override
  String get settingsPrivacy => 'Confidentialité';

  @override
  String get settingsAnalytics => 'Partager des données d’usage anonymes';

  @override
  String get settingsAnalyticsHint =>
      'Nous aide à voir quelles fonctions sont utilisées. Pas de pub, rien de ce que tu écris, aucun identifiant d’appareil.';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsHaptics => 'Retour haptique';

  @override
  String get settingsPhoneCalendars => 'Agendas du téléphone';

  @override
  String get settingsPhoneCalendarsHint =>
      'Affiche les événements des agendas de ton téléphone à côté de vos événements partagés. Ils restent sur ce téléphone et ne sont jamais partagés.';

  @override
  String get settingsPhoneCalendarsDenied =>
      'Oboje ne peut pas voir tes agendas. Tu peux l’autoriser quand tu veux dans les réglages de ton téléphone.';

  @override
  String get settingsPhoneCalendarsOpenSettings => 'Ouvrir les réglages';

  @override
  String get settingsPhoneCalendarsPick => 'Agendas à afficher';

  @override
  String get settingsPhoneCalendarsNone =>
      'Aucun agenda trouvé sur ce téléphone.';

  @override
  String get phoneExport => 'Ajouter les événements Oboje à mon agenda';

  @override
  String get phoneExportHint =>
      'Tes événements apparaissent dans l’agenda de ton téléphone et restent synchronisés dans les deux sens.';

  @override
  String get phoneExportExplainerTitle =>
      'Tes événements Oboje, dans ton agenda';

  @override
  String get phoneExportExplainerShared =>
      'Oboje ajoute vos événements partagés, et tes événements « Juste moi », à un agenda de ce téléphone. Les événements « Juste moi » de ton partenaire restent privés.';

  @override
  String get phoneExportExplainerBothWays =>
      'Modifie le titre, l’heure ou le lieu dans l’agenda et Oboje le met à jour pour vous deux. Supprime un événement là-bas et il est aussi supprimé dans Oboje, avec un instant pour annuler.';

  @override
  String get phoneExportExplainerOff =>
      'Désactive-le quand tu veux et Oboje retire ses événements de ton agenda.';

  @override
  String get phoneExportContinue => 'Continuer';

  @override
  String get phoneExportPickTitle => 'Choisir un agenda';

  @override
  String get phoneExportNewCalendar => 'Nouvel agenda « Oboje »';

  @override
  String get phoneExportNewCalendarHint =>
      'Garde les événements Oboje ensemble';

  @override
  String get phoneExportNewCalendarLocal => 'Uniquement sur ce téléphone';

  @override
  String get phoneExportUseCalendar => 'Utiliser cet agenda';

  @override
  String get phoneExportCreateFailed =>
      'Ce téléphone n’a pas pu créer de nouvel agenda. Choisis plutôt l’un des tiens.';

  @override
  String get phoneExportUnavailable =>
      'Cet agenda n’accepte pas de nouveaux événements. Choisis-en un autre.';

  @override
  String get phoneExportAccountLocal => 'Sur ce téléphone';

  @override
  String get phoneExportAccountOther => 'Autres';

  @override
  String phoneExportStatus(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements',
      one: '1 événement',
    );
    return 'Agenda : $name · $_temp0';
  }

  @override
  String phoneExportSynced(String time) {
    return 'synchronisé $time';
  }

  @override
  String get phoneExportSyncing => 'Synchronisation…';

  @override
  String get phoneExportSyncNow => 'Synchroniser';

  @override
  String get phoneExportChangeHint => 'Choisir un autre agenda';

  @override
  String get phoneExportPausedMassDelete =>
      'En pause : beaucoup d’événements Oboje ont disparu de ton agenda d’un coup. Rien n’a été supprimé dans Oboje.';

  @override
  String get phoneExportPausedCalendarMissing =>
      'En pause : l’agenda utilisé par Oboje n’existe plus. Choisis-en un autre pour continuer.';

  @override
  String get phoneExportPausedPermission =>
      'En pause : Oboje ne peut plus accéder à ton agenda.';

  @override
  String get phoneExportResume => 'Les rajouter';

  @override
  String get phoneExportChooseCalendar => 'Choisir un agenda';

  @override
  String get phoneExportAllowAccess => 'Autoriser l’accès';

  @override
  String get phoneExportPlusLapsed =>
      'En attente de Plus. Tes événements restent tels quels dans ton agenda.';

  @override
  String get phoneExportNeedsAccess =>
      'Oboje a besoin d’un accès complet à tes agendas pour y ajouter des événements. Tu peux l’autoriser dans les réglages de ton téléphone.';

  @override
  String get phoneExportRemoved =>
      'Les événements Oboje ont été retirés de ton agenda.';

  @override
  String phoneExportDeletedInPhone(String title) {
    return '« $title » a été supprimé dans l’agenda de ton téléphone';
  }

  @override
  String get phoneExportBannerTitle => 'Synchronisation de l’agenda en pause';

  @override
  String get phoneExportBannerReview => 'Voir';

  @override
  String get fromYourPhone => 'Depuis ton téléphone';

  @override
  String get deviceEventOpen => 'Ouvrir dans Calendrier';

  @override
  String get deviceEventNoTitle => '(Sans titre)';

  @override
  String get deviceEventReadOnlyNote =>
      'Visible par toi uniquement. Modifie-le dans l’app Calendrier.';

  @override
  String get settingsDisconnect => 'Déconnecter';

  @override
  String settingsDisconnectConfirmTitle(String name) {
    return 'Te déconnecter de $name ?';
  }

  @override
  String get settingsDisconnectConfirmBody =>
      'Vos listes, dépenses et événements partagés restent en arrière et ne seront plus affichés à aucun de vous deux. Chacun retrouvera son propre espace.';

  @override
  String get settingsCancel => 'Annuler';

  @override
  String settingsConnectedSince(String date) {
    return 'Ensemble depuis le $date';
  }

  @override
  String get settingsCurrencyLabel => 'Devise';

  @override
  String get settingsSignOut => 'Se déconnecter';

  @override
  String get settingsSignOutUnsyncedTitle =>
      'Te déconnecter avec des modifications non synchronisées ?';

  @override
  String settingsSignOutUnsyncedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count modifications n’ont pas été synchronisées et seront perdues si tu te déconnectes.',
      many:
          '$count modifications n’ont pas été synchronisées et seront perdues si tu te déconnectes.',
      one:
          '$count modification n’a pas été synchronisée et sera perdue si tu te déconnectes.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSignOutAnyway => 'Me déconnecter quand même';

  @override
  String get settingsDeleteAccount => 'Supprimer le compte';

  @override
  String get settingsDeleteAccountTitle => 'Supprimer ton compte ?';

  @override
  String settingsDeleteAccountBody(String appName) {
    return 'Cela supprime définitivement ton compte $appName et ton profil, et te déconnecte de tous tes appareils. Cette action est irréversible.\n\nTon partenaire garde l’espace que vous partagiez, avec toutes vos listes, votre argent et vos dates, comme son propre espace. Ce qui n’était que pour toi est effacé.\n\nLes modifications pas encore synchronisées peuvent être perdues.';
  }

  @override
  String settingsDeleteAccountBodySolo(String appName) {
    return 'Cela supprime définitivement ton compte $appName et ton profil, et te déconnecte de tous tes appareils. Cette action est irréversible.\n\nTes listes, dépenses, événements et pièces jointes sont supprimés sous 30 jours.\n\nLes modifications pas encore synchronisées peuvent être perdues.';
  }

  @override
  String settingsDeleteAccountTypeHint(String phrase) {
    return 'Saisis $phrase pour confirmer';
  }

  @override
  String get settingsDeleteAccountPhrase => 'SUPPRIMER';

  @override
  String get settingsDeleteAccountConfirm => 'Supprimer mon compte';

  @override
  String get settingsDeleteAccountOffline =>
      'Tu es hors ligne. Connecte-toi à internet pour supprimer ton compte. Rien n’a été supprimé.';

  @override
  String get settingsDeleteAccountFailed =>
      'Nous n’avons pas pu supprimer ton compte. Rien n’a été supprimé. Réessaie.';

  @override
  String settingsVersion(String version) {
    return 'Oboje $version';
  }

  @override
  String get description => 'Description';

  @override
  String get descriptionHint => 'Notes, taille, couleur…';

  @override
  String get link => 'Lien';

  @override
  String get linkHint => 'Colle un lien';

  @override
  String get copied => 'Copié';

  @override
  String get dueDate => 'Échéance';

  @override
  String get noDueDate => 'Sans échéance';

  @override
  String get estimatedCost => 'Coût estimé';

  @override
  String get assignedTo => 'Attribué à';

  @override
  String get assigneeMe => 'Toi';

  @override
  String get assigneePartner => 'Partenaire';

  @override
  String get formerPartner => 'Ancien partenaire';

  @override
  String get assigneeNobody => 'Personne';

  @override
  String get markPurchased => 'Marquer comme acheté';

  @override
  String get purchased => 'Acheté';

  @override
  String get undoPurchase => 'Annuler';

  @override
  String get purchasedSnack => 'Ajouté à tes achats';

  @override
  String get addExpense => 'Ajouter une dépense';

  @override
  String get save => 'Enregistrer';

  @override
  String get quickAddItemTitle => 'Ajouter un article';

  @override
  String get add => 'Ajouter';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get createListFirst => 'Crée d’abord une liste';

  @override
  String itemAddedTo(String list) {
    return 'Ajouté à $list';
  }

  @override
  String get addTransactionTitle => 'Ajouter une opération';

  @override
  String get addIncome => 'Ajouter un revenu';

  @override
  String get addToFund => 'Ajouter à l’objectif';

  @override
  String get withdrawFromFund => 'Retirer';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get closeLabel => 'Fermer';

  @override
  String get deleteTransactionAction => 'Supprimer l’opération';

  @override
  String get deleteTransactionConfirmTitle => 'Supprimer cette opération ?';

  @override
  String get deleteTransactionConfirmBody =>
      'Elle sera supprimée pour vous deux.';

  @override
  String get discardExpenseTitle => 'Abandonner cette dépense ?';

  @override
  String get discardEntryTitle => 'Abandonner cette saisie ?';

  @override
  String get discardEventTitle => 'Abandonner cet événement ?';

  @override
  String get discardEntryBody => 'Ce que tu as saisi sera perdu.';

  @override
  String get discardAction => 'Abandonner';

  @override
  String get keepEditingAction => 'Continuer';

  @override
  String get numpadDecimal => 'Séparateur décimal';

  @override
  String get titleFieldHint => 'Pour quoi ?';

  @override
  String chipPaidBy(String name) {
    return 'Payé par $name';
  }

  @override
  String get chipPaidByYou => 'Payé par toi';

  @override
  String get paidByYou => 'payé par toi';

  @override
  String get chipDateYesterday => 'Hier';

  @override
  String get chipDatePick => 'Choisir une date';

  @override
  String get chipDone => 'OK';

  @override
  String get chipPaidByTitle => 'Payé par';

  @override
  String get chipDateTitle => 'Date';

  @override
  String get chipCategoryTitle => 'Catégorie';

  @override
  String get chipFundTitle => 'Objectif';

  @override
  String amountSemanticsEmpty(String currency) {
    return 'Montant, zéro $currency';
  }

  @override
  String amountSemanticsWhole(int whole, String currency) {
    return 'Montant, $whole $currency';
  }

  @override
  String amountSemanticsFraction(
    int whole,
    String currency,
    int fraction,
    String unit,
  ) {
    return 'Montant, $whole $currency et $fraction $unit';
  }

  @override
  String get fractionUnitCents => 'centimes';

  @override
  String get fractionUnitThousandths => 'millièmes';

  @override
  String get typeExpense => 'Dépense';

  @override
  String get typeIncome => 'Revenu';

  @override
  String get typeFund => 'Objectif';

  @override
  String get payerMe => 'Toi';

  @override
  String get payerShared => 'Partagé';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get note => 'Note';

  @override
  String get noteHint => 'Ajouter une note';

  @override
  String get receipt => 'Reçu';

  @override
  String get addReceipt => 'Ajouter un reçu';

  @override
  String get hasReceipt => 'Avec reçu';

  @override
  String get chooseCategory => 'Choisir une catégorie';

  @override
  String get chooseFund => 'Choisir un objectif';

  @override
  String get transactionSaved => 'Opération enregistrée';

  @override
  String get editTransactionTitle => 'Modifier l’opération';

  @override
  String get transactionDeleted => 'Opération supprimée';

  @override
  String get financeTitle => 'Argent';

  @override
  String monthSpend(String month) {
    return 'DÉPENSES · $month';
  }

  @override
  String get segmentTransactions => 'Opérations';

  @override
  String get segmentFunds => 'Objectifs';

  @override
  String get filterAll => 'Tout';

  @override
  String get todayLabel => 'AUJOURD’HUI';

  @override
  String get yesterdayLabel => 'HIER';

  @override
  String paidBy(String name) {
    return 'payé par $name';
  }

  @override
  String get newFund => 'Nouvel objectif';

  @override
  String get editFund => 'Modifier l’objectif';

  @override
  String get deleteFund => 'Supprimer l’objectif';

  @override
  String get fundNotEmpty =>
      'Retire le solde jusqu’à zéro avant de supprimer cet objectif.';

  @override
  String get fundInUse => 'Cet objectif est utilisé par une récurrence';

  @override
  String get insufficientFunds => 'Pas assez dans cet objectif.';

  @override
  String availableBalance(String amount) {
    return 'Disponible : $amount';
  }

  @override
  String get fundName => 'Nom de l’objectif';

  @override
  String get fundTarget => 'Montant cible';

  @override
  String get fundDeadlineLabel => 'Échéance';

  @override
  String get fundGoalTitle => 'Objectif';

  @override
  String get fundGoalOptional => 'Facultatif';

  @override
  String get fundIconTitle => 'Icône';

  @override
  String get fundByTitle => 'Pour le';

  @override
  String get fundClear => 'Effacer';

  @override
  String fundSaveMonthly(String amount, String month) {
    return 'Mets de côté $amount par mois pour y arriver d’ici $month';
  }

  @override
  String get fundDatePassed => 'La date cible est passée';

  @override
  String fundDeadline(String date) {
    return 'd’ici le $date';
  }

  @override
  String fundOf(String current, String target) {
    return '$current sur $target';
  }

  @override
  String get goalReached => 'Objectif atteint';

  @override
  String toGo(String amount) {
    return 'encore $amount';
  }

  @override
  String get fundBalanceLabel => 'SOLDE';

  @override
  String get deposit => 'Verser';

  @override
  String get withdraw => 'Retirer';

  @override
  String get history => 'Historique';

  @override
  String get emptyFundsTitle => 'Aucun objectif pour l’instant';

  @override
  String get emptyFundsBody => 'Crée-en un pour économiser ensemble.';

  @override
  String get emptyFundsBodySolo => 'Crée-en un pour commencer à économiser.';

  @override
  String get recurringTitle => 'Récurrentes';

  @override
  String get newRecurring => 'Nouvelle récurrence';

  @override
  String get editRecurring => 'Modifier la récurrence';

  @override
  String get frequencyWeekly => 'Chaque semaine';

  @override
  String get frequencyMonthly => 'Chaque mois';

  @override
  String get frequencyYearly => 'Chaque année';

  @override
  String nextRun(String date) {
    return 'prochaine : $date';
  }

  @override
  String get firstRun => 'Première fois';

  @override
  String get ruleDeleted => 'Récurrence supprimée';

  @override
  String get emptyRecurringTitle => 'Aucune récurrence pour l’instant';

  @override
  String get emptyRecurringBody =>
      'Crée-en une pour les factures et virements qui se répètent chaque semaine, mois ou année.';

  @override
  String get recurringSubscription => 'Abonnement';

  @override
  String get recurringSubscriptionHint => 'Streaming, applis, adhésions';

  @override
  String get recurringSectionSubscriptions => 'Abonnements';

  @override
  String get recurringSectionBills => 'Factures';

  @override
  String get recurringSectionIncome => 'Revenus et épargne';

  @override
  String get recurringEveryMonth => 'Part chaque mois';

  @override
  String recurringPerMonth(String amount) {
    return '$amount par mois';
  }

  @override
  String recurringPerYear(String amount) {
    return '$amount par an';
  }

  @override
  String recurringSubscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements',
      one: '1 abonnement',
    );
    return '$_temp0';
  }

  @override
  String get recurringDueToday => 'aujourd’hui';

  @override
  String get recurringDueTomorrow => 'demain';

  @override
  String recurringDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get recurringPaused => 'En pause';

  @override
  String recurringEntryActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actives',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String get recurringEntryEmpty => 'Ajoute le loyer, les abonnements…';

  @override
  String get categoriesTitle => 'Catégories';

  @override
  String get categoryName => 'Nom de la catégorie';

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get renameCategory => 'Renommer la catégorie';

  @override
  String get categoryInUse =>
      'Cette catégorie est utilisée par une opération et ne peut pas être supprimée.';

  @override
  String get categoryDeleted => 'Catégorie supprimée';

  @override
  String get kindExpense => 'Dépense';

  @override
  String get kindIncome => 'Revenu';

  @override
  String get cancel => 'Annuler';

  @override
  String get calendarTitle => 'Agenda';

  @override
  String get todayGroup => 'AUJOURD’HUI';

  @override
  String get thisWeekGroup => 'CETTE SEMAINE';

  @override
  String get laterGroup => 'PLUS TARD';

  @override
  String get earlier => 'Avant';

  @override
  String get allDay => 'Toute la journée';

  @override
  String get newEvent => 'Nouvel événement';

  @override
  String get editEvent => 'Modifier l’événement';

  @override
  String get eventTitleHint => 'Titre de l’événement';

  @override
  String get location => 'Lieu';

  @override
  String get locationHint => 'Lieu';

  @override
  String get reminder => 'Rappel';

  @override
  String get reminderNone => 'Aucun';

  @override
  String get reminder15m => '15 min';

  @override
  String get reminder1h => '1 h';

  @override
  String get reminder1d => '1 jour';

  @override
  String get reminder1w => '1 sem.';

  @override
  String get noReminder => 'Aucun rappel';

  @override
  String remindBefore(String label) {
    return 'Rappel $label avant';
  }

  @override
  String reminderBody(String label, String time) {
    return 'dans $label · $time';
  }

  @override
  String get pinCountdown => 'Épingler le compte à rebours sur l’accueil';

  @override
  String get showCountdownOnHome =>
      'Afficher le compte à rebours sur l’accueil';

  @override
  String get deleteEvent => 'Supprimer l’événement';

  @override
  String deleteEventConfirm(String title) {
    return 'Supprimer « $title » ? Cette action est irréversible.';
  }

  @override
  String get eventDeleted => 'Événement supprimé';

  @override
  String deleteRepeatingEventConfirm(String title) {
    return 'Supprimer « $title » et toutes ses répétitions ? Les exceptions ponctuelles ne sont pas encore possibles, donc toute la série sera supprimée. Cette action est irréversible.';
  }

  @override
  String get eventEnds => 'Fin';

  @override
  String get eventEndDate => 'Date de fin';

  @override
  String get eventEndTime => 'Heure de fin';

  @override
  String get eventEndError => 'La fin doit être après le début.';

  @override
  String get repeat => 'Répéter';

  @override
  String get repeatNever => 'Jamais';

  @override
  String get repeatDaily => 'Tous les jours';

  @override
  String get repeatWeekly => 'Chaque semaine';

  @override
  String get repeatEveryTwoWeeks => 'Toutes les 2 semaines';

  @override
  String get repeatMonthly => 'Chaque mois';

  @override
  String get repeatYearly => 'Chaque année';

  @override
  String get repeatUntil => 'Jusqu’au';

  @override
  String get repeatUntilDate => 'Date limite';

  @override
  String get repeatUntilError =>
      'La date limite est avant la première occurrence.';

  @override
  String get repeatSeriesNote =>
      'Les modifications s’appliquent à toute la série.';

  @override
  String repeatsUntil(String rule, String date) {
    return '$rule jusqu’au $date';
  }

  @override
  String get eventWhatsHappening => 'Quel est le programme ?';

  @override
  String get addEvent => 'Ajouter un événement';

  @override
  String get eventChipDate => 'Date';

  @override
  String get eventChipTime => 'Heure';

  @override
  String get eventChipMore => 'Plus';

  @override
  String get eventMoreTitle => 'Plus';

  @override
  String get eventPinned => 'Épinglé';

  @override
  String get eventAudienceTogether => 'Ensemble';

  @override
  String get eventAudienceJustMe => 'Juste moi';

  @override
  String get eventPersonalYou => 'Juste toi';

  @override
  String eventPersonalPartner(String name) {
    return 'Juste $name';
  }

  @override
  String get tomorrow => 'Demain';

  @override
  String get thisWeekend => 'Ce week-end';

  @override
  String get nextWeek => 'Semaine prochaine';

  @override
  String get eventStarts => 'Début';

  @override
  String get eventLastDay => 'Dernier jour';

  @override
  String get durationHalfHour => '30 min';

  @override
  String get durationOneHour => '1 h';

  @override
  String get durationTwoHours => '2 h';

  @override
  String get durationEvening => 'Toute la soirée';

  @override
  String get durationNoEnd => 'Sans fin';

  @override
  String get repeatEveryDay => 'Tous les jours';

  @override
  String get repeatEveryWeek => 'Chaque semaine';

  @override
  String get repeatEveryTwoWeeksPhrase => 'Toutes les 2 semaines';

  @override
  String get repeatEveryMonth => 'Chaque mois';

  @override
  String get repeatEveryYear => 'Chaque année';

  @override
  String eventSummaryRepeat(String rule, String when) {
    return '$rule · à partir de $when';
  }

  @override
  String eventSummaryUntil(String summary, String date) {
    return '$summary · jusqu’au $date';
  }

  @override
  String eventSummaryJoin(String day, String time) {
    return '$day · $time';
  }

  @override
  String eventSummaryRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String eventWhenSemantics(String summary) {
    return 'Quand : $summary. Appuie pour changer la date.';
  }

  @override
  String reminderChipValue(String label) {
    return '$label avant';
  }

  @override
  String get calendarWeek => 'Semaine';

  @override
  String get calendarMonth => 'Mois';

  @override
  String get calendarToday => 'Aujourd’hui';

  @override
  String get calendarNothingThisDay => 'Rien de prévu ce jour';

  @override
  String calendarDayLabel(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements',
      many: '$count événements',
      one: '$count événement',
      zero: 'aucun événement',
    );
    return '$date, $_temp0';
  }

  @override
  String calendarDayHeader(String date, int count) {
    return '$date · $count';
  }

  @override
  String pinnedDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      many: '$days jours',
      one: '$days jour',
      zero: 'Aujourd’hui',
    );
    return 'ÉPINGLÉ · $_temp0';
  }

  @override
  String get seeAll => 'Tout voir';

  @override
  String get homeActiveLists => 'Listes actives';

  @override
  String get homeUpcoming => 'À venir';

  @override
  String get homeRecentActivity => 'Activité récente';

  @override
  String homeSpentTogether(String month) {
    return 'Dépensé ensemble en $month';
  }

  @override
  String homeSpent(String month) {
    return 'Dépensé en $month';
  }

  @override
  String get homeInviteTitle => 'Fait pour deux';

  @override
  String get homeInviteBody =>
      'Invite ton partenaire et partage tout ce que tu as ajouté ici.';

  @override
  String get homeInviteAction => 'Inviter';

  @override
  String get homeInviteDismiss => 'Fermer';

  @override
  String homeExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses',
      one: '1 dépense',
    );
    return '$_temp0';
  }

  @override
  String activityAddedItem(String name, String item, String list) {
    return '$name a ajouté $item à $list';
  }

  @override
  String activityAddedItems(String name, int count, String list) {
    return '$name a ajouté $count articles à $list';
  }

  @override
  String activityCheckedItem(String name, String item, String list) {
    return '$name a coché $item dans $list';
  }

  @override
  String activityCheckedItems(String name, int count, String list) {
    return '$name a coché $count articles dans $list';
  }

  @override
  String checkedByCaption(String name) {
    return 'par $name';
  }

  @override
  String activityLoggedExpense(String name, String amount) {
    return '$name a enregistré $amount';
  }

  @override
  String activityLoggedExpenseIn(String name, String amount, String category) {
    return '$name a enregistré $amount · $category';
  }

  @override
  String activityAddedEvent(String name, String title, String date) {
    return '$name a ajouté $title le $date';
  }

  @override
  String partnerActive(String name, String ago) {
    return 'Dernière activité de $name : $ago';
  }

  @override
  String partnerJoined(String name) {
    return '$name a rejoint';
  }

  @override
  String get partnerJoinedGeneric => 'Ton partenaire a rejoint';

  @override
  String partnerDeletedAccount(String name) {
    return '$name a supprimé son compte. Tes listes, ton argent et tes dates sont toujours là.';
  }

  @override
  String get partnerDeletedAccountGeneric =>
      'Ton partenaire a supprimé son compte. Tes listes, ton argent et tes dates sont toujours là.';

  @override
  String get pinHintTitle => 'Épingler un événement';

  @override
  String get pinHintBody =>
      'Épingle une date dans l’agenda et elle apparaît ici sous forme de compte à rebours.';

  @override
  String get openCalendar => 'Ouvrir l’agenda';

  @override
  String get relativeJustNow => 'à l’instant';

  @override
  String relativeMinutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String relativeHoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String get relativeYesterday => 'hier';

  @override
  String relativeDaysAgo(int count) {
    return 'il y a $count jours';
  }

  @override
  String get splashOffline => 'Serveur injoignable. Nouvelle tentative…';

  @override
  String get splashRetry => 'Réessayer';

  @override
  String countdownDaysShort(int days) {
    return '$days j';
  }

  @override
  String get countdownTomorrow => 'Demain';

  @override
  String get pinnedLabel => 'Épinglé';

  @override
  String get syncDone => 'Synchronisé';

  @override
  String get budget => 'Budget';

  @override
  String get budgetOptional => 'Budget (facultatif)';

  @override
  String get budgetNone => 'Pas de budget';

  @override
  String get budgetSet => 'Définir un budget';

  @override
  String get budgetEdit => 'Modifier le budget';

  @override
  String get budgetRemove => 'Supprimer le budget';

  @override
  String get budgetSpentSoFar => 'Dépensé jusqu’ici';

  @override
  String budgetOf(String spent, String budget) {
    return '$spent sur $budget';
  }

  @override
  String budgetRemaining(String amount) {
    return 'encore $amount';
  }

  @override
  String budgetOverBy(String amount) {
    return '$amount au-dessus du budget';
  }

  @override
  String budgetSemantics(
    String budget,
    String spent,
    String planned,
    String status,
  ) {
    return 'Budget $budget. Dépensé : $spent. Prévu : $planned. $status';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String get doneAction => 'OK';

  @override
  String get swipeDeleteHint => 'Glisse vers la gauche pour supprimer';

  @override
  String get deleteItemConfirmTitle => 'Supprimer cet article ?';

  @override
  String get deleteItemConfirmBody => 'Il sera supprimé pour vous deux.';

  @override
  String get deleteConfirmBodySolo => 'Cela sera supprimé.';

  @override
  String get itemSaved => 'Enregistré';

  @override
  String get itemTitleHint => 'Article';

  @override
  String get itemNotesHint => 'Ajouter des notes';

  @override
  String get chipPrice => 'Prix';

  @override
  String get chipPriceRemove => 'Supprimer le prix';

  @override
  String get chipAssignee => 'Attribué à';

  @override
  String get chipLink => 'Lien';

  @override
  String get dueTomorrow => 'Demain';

  @override
  String get dueThisWeekend => 'Ce week-end';

  @override
  String get dueNextWeek => 'Semaine prochaine';

  @override
  String get dueCalendar => 'Choisir une date';

  @override
  String get dueDateTitle => 'Échéance';

  @override
  String get assigneeTitle => 'Attribué à';

  @override
  String get linkTitle => 'Lien';

  @override
  String get settingsLanguageSection => 'LANGUE';

  @override
  String get settingsLanguageSystem => 'Langue de l’appareil';

  @override
  String get onboardingTitle => 'Préparons ton espace';

  @override
  String get onboardingShoppingList => 'Créer une liste de courses';

  @override
  String get onboardingExpense => 'Noter une dépense partagée';

  @override
  String get onboardingExpenseSolo => 'Noter une dépense';

  @override
  String get onboardingEvent => 'Ajouter une date à retenir';

  @override
  String get onboardingSkip => 'Passer pour l’instant';

  @override
  String get onboardingShoppingListName => 'Courses';

  @override
  String settingsCurrencyChangeTitle(String code) {
    return 'Passer à la devise $code ?';
  }

  @override
  String settingsCurrencyChangeBody(String name) {
    return 'Vous verrez tous les deux les montants en $name. Les montants existants ne sont pas convertis.';
  }

  @override
  String settingsCurrencyChangeBodySolo(String name) {
    return 'Les montants seront affichés en $name. Les montants existants ne sont pas convertis.';
  }

  @override
  String get settingsCurrencyChangeConfirm => 'Changer';

  @override
  String get settingsCurrencyOffline =>
      'Tu es hors ligne. Connecte-toi à internet pour changer la devise.';

  @override
  String get oftenAdded => 'Souvent ajoutés';

  @override
  String get startShopping => 'Faire les courses';

  @override
  String shoppingProgress(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get shoppingInCart => 'Dans le panier';

  @override
  String get shoppingAllDone => 'Tout est fait';

  @override
  String get shoppingAllDoneBody => 'Tout est dans le panier.';

  @override
  String get shoppingFinish => 'Terminer';

  @override
  String get logAsExpense => 'Noter comme dépense';

  @override
  String listExpenseNote(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      many: '$count articles',
      one: '$count article',
    );
    return '$name · $_temp0';
  }

  @override
  String get expenseLogged => 'Dépense enregistrée';

  @override
  String get clearTickedItems => 'Retirer les articles cochés';

  @override
  String itemsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles retirés',
      many: '$count articles retirés',
      one: '$count article retiré',
    );
    return '$_temp0';
  }

  @override
  String get shoppingEmpty => 'Plus rien à acheter';

  @override
  String get overviewEntryTitle => 'Bilan des dépenses';

  @override
  String get overviewEntrySubtitle => 'Par catégorie et par payeur';

  @override
  String get overviewTitle => 'Dépenses';

  @override
  String get overviewTotalCaption => 'TOTAL DÉPENSÉ';

  @override
  String get overviewFirstMonth => 'Premier mois';

  @override
  String overviewLess(String amount, String month) {
    return '$amount de moins qu’en $month';
  }

  @override
  String overviewMore(String amount, String month) {
    return '$amount de plus qu’en $month';
  }

  @override
  String overviewSame(String month) {
    return 'Comme en $month';
  }

  @override
  String get overviewByCategory => 'Par catégorie';

  @override
  String get overviewUncategorized => 'Sans catégorie';

  @override
  String get overviewWhoPaid => 'Qui a payé';

  @override
  String overviewYouPaid(String amount) {
    return 'Tu as payé $amount';
  }

  @override
  String overviewPartnerPaid(String name, String amount) {
    return '$name a payé $amount';
  }

  @override
  String overviewSharedPaid(String amount) {
    return 'Partagé $amount';
  }

  @override
  String get overviewDaily => 'Rythme quotidien';

  @override
  String overviewEmptyTitle(String month) {
    return 'Aucune dépense en $month';
  }

  @override
  String get overviewEmptyBody => 'Ajoute une dépense et elle apparaîtra ici.';

  @override
  String get overviewPrevMonth => 'Mois précédent';

  @override
  String get overviewNextMonth => 'Mois suivant';

  @override
  String overviewCategorySemantics(String name, int percent) {
    return '$name $percent pour cent';
  }

  @override
  String overviewChartSemantics(String summary) {
    return 'Dépenses par catégorie : $summary';
  }

  @override
  String overviewDailySemantics(int day) {
    return 'Dépenses quotidiennes, maximum le jour $day';
  }

  @override
  String get shortcutAddToList => 'Ajouter à la liste';

  @override
  String get shortcutLogExpense => 'Noter une dépense';

  @override
  String get shortcutAddEvent => 'Ajouter un événement';

  @override
  String get shortcutStartShopping => 'Faire les courses';

  @override
  String deepLinkItemAdded(String item, String list) {
    return 'Ajout de $item à $list';
  }

  @override
  String get widgetWhenToday => 'Aujourd’hui';

  @override
  String get widgetWhenTomorrow => 'Demain';

  @override
  String widgetWhenInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      many: 'Dans $count jours',
      one: 'Dans $count jour',
    );
    return '$_temp0';
  }

  @override
  String get widgetNoUpcoming => 'Aucune date à venir';

  @override
  String get widgetNoUpcomingHint => 'Planifiez quelque chose ensemble.';

  @override
  String get widgetNoUpcomingHintSolo => 'Ajoute une date pour la voir ici.';

  @override
  String get widgetNotPaired => 'Pas encore de connexion';

  @override
  String get widgetNoLists => 'Aucune liste';

  @override
  String get widgetListDone => 'Plus rien à prendre';

  @override
  String widgetMore(int count) {
    return '+$count de plus';
  }

  @override
  String pushPrimerTitle(String name) {
    return 'Recevoir une alerte quand $name ajoute quelque chose ?';
  }

  @override
  String get pushPrimerTitleNoName =>
      'Recevoir une alerte quand quelque chose est ajouté ?';

  @override
  String get pushPrimerBody =>
      'Nous te prévenons des listes, dépenses et projets partagés. Tu choisis quoi, et tu peux définir des heures calmes.';

  @override
  String get pushPrimerAccept => 'Activer';

  @override
  String get pushPrimerDecline => 'Pas maintenant';

  @override
  String get pushToastOpen => 'Ouvrir';

  @override
  String get settingsNotificationsSection => 'NOTIFICATIONS';

  @override
  String get notifEnabled => 'Notifications';

  @override
  String get notifLists => 'Changements de listes';

  @override
  String get notifExpenses => 'Dépenses';

  @override
  String get notifCalendar => 'Agenda';

  @override
  String get notifQuietHours => 'Heures calmes';

  @override
  String get notifQuietFrom => 'De';

  @override
  String get notifQuietTo => 'À';

  @override
  String get notifQuietHint => 'Aucune notification entre ces heures.';

  @override
  String get notifSystemOff =>
      'Les notifications sont désactivées pour Oboje dans les réglages de ton téléphone. Tu peux les autoriser quand tu veux.';

  @override
  String get plusHeroSubtitle => 'pour vous deux';

  @override
  String get plusHeroSubtitleSolo =>
      'pour toi, et pour vous deux dès que ton partenaire te rejoint';

  @override
  String get plusBadge => 'Plus';

  @override
  String get plusBenefitsTitle => 'Ce que vous obtenez';

  @override
  String get plusBenefitPhotos => 'Photos sur les éléments et les reçus';

  @override
  String get plusBenefitBudgets => 'Budgets par liste et par catégorie';

  @override
  String get plusBenefitOverview =>
      'Aperçu des dépenses, tendances et export CSV';

  @override
  String get plusBenefitGoals => 'Plus d’un objectif d’épargne';

  @override
  String get plusBenefitWidgets => 'Widgets sur l’écran d’accueil';

  @override
  String get plusBenefitPhoneCalendars =>
      'Synchronisation dans les deux sens avec l’agenda du téléphone';

  @override
  String get plusBenefitAppIcons => 'Icônes d’app alternatives';

  @override
  String get plusPlanYearly => 'Annuel';

  @override
  String get plusPlanMonthly => 'Mensuel';

  @override
  String get plusSavePercent => 'Économisez 37 %';

  @override
  String plusPricePerYear(String price) {
    return '$price/an';
  }

  @override
  String plusPricePerMonth(String price) {
    return '$price/mois';
  }

  @override
  String get plusPlaceholderYearlyPrice => '29,99 €';

  @override
  String get plusPlaceholderMonthlyPrice => '3,99 €';

  @override
  String get plusStartTrial => 'Commencer l’essai gratuit de 7 jours';

  @override
  String get plusComingSoon => 'Bientôt disponible';

  @override
  String get plusRestore => 'Restaurer les achats';

  @override
  String get plusSmallPrint =>
      'L’abonnement se renouvelle automatiquement jusqu’à son annulation. Vous pouvez l’annuler à tout moment dans les réglages de l’App Store ou de Google Play.';

  @override
  String get plusTerms => 'Conditions';

  @override
  String get plusPrivacy => 'Confidentialité';

  @override
  String get plusReassurance =>
      'Un seul abonnement couvre les deux partenaires';

  @override
  String get plusReassuranceSolo =>
      'Quand ton partenaire te rejoint, Plus vous couvre tous les deux';

  @override
  String get plusNoticeUnavailable =>
      'Les achats ne sont pas encore disponibles.';

  @override
  String get plusNoticeRestored => 'Achats restaurés.';

  @override
  String get plusNoticeNothingToRestore => 'Rien à restaurer.';

  @override
  String get plusNoticeFailed => 'Une erreur est survenue. Réessayez.';

  @override
  String get plusSubscribe => 'S’abonner';

  @override
  String get plusNoticeNetwork =>
      'Pas de connexion. Vérifiez votre internet et réessayez.';

  @override
  String get plusNoticeNotAllowed =>
      'Les achats ne sont pas autorisés sur cet appareil ou ce compte.';

  @override
  String get plusNoticePending => 'Votre achat attend une approbation.';

  @override
  String plusSettingsActiveUntil(String date) {
    return 'Actif jusqu’au $date';
  }

  @override
  String get plusSettingsFree => 'Gratuit';

  @override
  String get plusGoalLockedHint =>
      'Un deuxième objectif d’épargne fait partie d’Oboje Plus';

  @override
  String get widgetLocked => 'Débloquer avec Oboje Plus';

  @override
  String get monthlyBudgetTitle => 'Budget du mois';

  @override
  String get monthlyBudgetEmptyPrompt => 'Définir une limite mensuelle';

  @override
  String get monthlyBudgetSheetTitle => 'Limite mensuelle';

  @override
  String get monthlyBudgetRemove => 'Supprimer la limite';

  @override
  String monthlyBudgetOfLimit(String limit) {
    return 'sur $limit';
  }

  @override
  String monthlyBudgetLeft(String amount) {
    return 'encore $amount';
  }

  @override
  String monthlyBudgetOver(String amount) {
    return '$amount au-dessus';
  }

  @override
  String monthlyBudgetDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours restants',
      one: '1 jour restant',
    );
    return '$_temp0';
  }

  @override
  String monthlyBudgetPerDay(String amount) {
    return '≈ $amount par jour';
  }

  @override
  String monthlyBudgetLeftThisMonth(String amount) {
    return 'Encore $amount ce mois-ci';
  }

  @override
  String monthlyBudgetLeftAfterThis(String amount) {
    return 'Encore $amount après ça';
  }

  @override
  String monthlyBudgetOverTheLimit(String amount) {
    return '$amount au-dessus de la limite';
  }

  @override
  String get monthlyBudgetOffline =>
      'Tu es hors ligne. Connecte-toi à internet pour modifier la limite mensuelle.';

  @override
  String monthlyBudgetSemantics(String spent, String limit, String status) {
    return 'Budget du mois : $spent dépensés sur $limit, $status';
  }

  @override
  String get settingsAboutSection => 'À PROPOS';

  @override
  String get whatsNewTitle => 'Nouveautés';

  @override
  String whatsNewSheetTitle(String version) {
    return 'Nouveautés de la version $version';
  }

  @override
  String get whatsNewGotIt => 'Compris';

  @override
  String whatsNewVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get whatsNew110CalendarSyncTitle =>
      'Synchronisation avec l’agenda du téléphone';

  @override
  String get whatsNew110CalendarSyncBody =>
      'Les événements partagés vont dans l’agenda de votre choix, et les modifications faites là-bas reviennent dans Oboje.';

  @override
  String get whatsNew110MoneyToolsTitle => 'Un budget plus malin';

  @override
  String get whatsNew110MoneyToolsBody =>
      'Des budgets par catégorie avec alertes à 80 % et 100 %, les tendances sur plusieurs mois et l’export CSV.';

  @override
  String get whatsNew110ReceiptArchiveTitle => 'Archive des reçus';

  @override
  String get whatsNew110ReceiptArchiveBody =>
      'Tous vos reçus au même endroit, avec la date de fin de garantie et un rappel un mois avant.';

  @override
  String get whatsNew110BudgetTitle => 'Limite de dépenses mensuelle';

  @override
  String get whatsNew110BudgetBody =>
      'Fixe une limite mensuelle dans Argent et vois ce qu’il reste en ajoutant tes dépenses.';

  @override
  String get whatsNew110ReceiptTitle => 'Scanner des reçus';

  @override
  String get whatsNew110ReceiptBody =>
      'Prends un reçu en photo pour remplir le montant et la date ; la photo reste liée à la dépense.';

  @override
  String get whatsNew110ScanListTitle => 'Scanner une liste de courses';

  @override
  String get whatsNew110ScanListBody =>
      'Prends en photo une liste écrite à la main et ses articles s’ajoutent à la tienne.';

  @override
  String get whatsNew110CalendarWidgetsTitle => 'Widgets d’agenda';

  @override
  String get whatsNew110CalendarWidgetsBody =>
      'Votre prochaine date dans un petit widget, ou la semaine à venir dans un plus grand.';

  @override
  String get whatsNew110WeeklyCheckInTitle => 'Point de la semaine';

  @override
  String get whatsNew110WeeklyCheckInBody =>
      'Un court aperçu de votre semaine partagée, chaque dimanche.';

  @override
  String get whatsNew110MomentsTitle => 'Petits mercis et récap mensuel';

  @override
  String get whatsNew110MomentsBody =>
      'Envoie un merci rapide et retrouve chaque mois ce que vous avez accompli ensemble.';

  @override
  String get whatsNew110CalendarFixesTitle => 'Corrections de l’agenda';

  @override
  String get whatsNew110CalendarFixesBody =>
      'Les événements gardent bien la date choisie et les comptes à rebours sont justes.';

  @override
  String get widgetNothingPlanned => 'Rien de prévu';

  @override
  String get widgetAddDateHint => 'Ajouter une date';

  @override
  String get thanksAction => 'Merci';

  @override
  String get thanksDone => 'Remercié';

  @override
  String activityThankedYou(String name, String what) {
    return '$name t’a remercié pour $what';
  }

  @override
  String activityThankedYouPlain(String name) {
    return '$name t’a remercié';
  }

  @override
  String get notifThanks => 'Remerciements';

  @override
  String recapTitleTogether(String month) {
    return 'Votre $month à deux';
  }

  @override
  String recapTitleSolo(String month) {
    return 'Ton $month';
  }

  @override
  String get recapCardSubtitle => 'Voyez comment ça s’est passé';

  @override
  String get recapCardSubtitleSolo => 'Vois comment ça s’est passé';

  @override
  String get recapDismiss => 'Masquer le récap';

  @override
  String get recapIntroBody => 'Voici ce que vous avez accompli tous les deux.';

  @override
  String get recapIntroBodySolo => 'Un retour en arrière rien que pour toi.';

  @override
  String recapDatesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rendez-vous dans votre agenda',
      one: 'rendez-vous dans votre agenda',
    );
    return '$_temp0';
  }

  @override
  String recapTickedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'éléments cochés',
      one: 'élément coché',
    );
    return '$_temp0';
  }

  @override
  String recapListsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'listes terminées',
      one: 'liste terminée',
    );
    return '$_temp0';
  }

  @override
  String get recapSpentTogether => 'dépensés ensemble';

  @override
  String get recapSpent => 'dépensés';

  @override
  String get recapWhereItWent => 'Où est passé l’argent';

  @override
  String recapChangeLess(int percent) {
    return '$percent % de moins que le mois précédent';
  }

  @override
  String recapChangeMore(int percent) {
    return '$percent % de plus que le mois précédent';
  }

  @override
  String get recapChangeSame => 'À peu près comme le mois précédent';

  @override
  String recapGoalAt(String name, int percent) {
    return '$name est à $percent %';
  }

  @override
  String recapGoalSaved(String amount) {
    return '$amount épargnés dans le mois';
  }

  @override
  String recapGoalReached(String name) {
    return 'Objectif atteint : $name';
  }

  @override
  String recapThanksLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'remerciements échangés',
      one: 'remerciement échangé',
    );
    return '$_temp0';
  }

  @override
  String recapHighlightBusiestWeek(String range) {
    return 'La semaine la plus chargée : $range';
  }

  @override
  String recapHighlightTopList(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return 'Le plus coché : $name ($_temp0)';
  }

  @override
  String get recapYou => 'Toi';

  @override
  String get recapDone => 'Terminé';

  @override
  String get goalCelebrationTitle => 'Objectif atteint !';

  @override
  String goalCelebrationBody(String name) {
    return 'Vous avez atteint $name ensemble.';
  }

  @override
  String goalCelebrationBodySolo(String name) {
    return 'Tu as atteint $name.';
  }

  @override
  String get goalCelebrationButton => 'Super !';

  @override
  String get checkinCardTitle => 'Votre semaine partagée';

  @override
  String get checkinCardTitleSolo => 'Ta semaine';

  @override
  String get checkinCardBody =>
      'Regarde la semaine écoulée et celle qui arrive. Ça prend deux minutes.';

  @override
  String get checkinCardAction => 'Commencer';

  @override
  String get checkinSkip => 'Passer';

  @override
  String get checkinLoadError =>
      'Impossible de préparer ta semaine. Réessaie dans un instant.';

  @override
  String get checkinSectionGoals => 'Objectifs d’épargne';

  @override
  String get checkinWeekHeadline => 'Voici votre semaine partagée';

  @override
  String get checkinWeekHeadlineSolo => 'Voici ta semaine';

  @override
  String checkinEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements',
      one: '1 événement',
    );
    return '$_temp0 à l’agenda';
  }

  @override
  String checkinMore(int count) {
    return '+$count autres';
  }

  @override
  String checkinTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments cochés',
      one: '1 élément coché',
    );
    return '$_temp0';
  }

  @override
  String checkinTickedSplit(int me, int partner, String name) {
    return 'Toi : $me · $name : $partner';
  }

  @override
  String checkinAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux éléments ajoutés',
      one: '1 nouvel élément ajouté',
    );
    return '$_temp0';
  }

  @override
  String checkinMoneyHeadline(String amount) {
    return '$amount dépensés cette semaine';
  }

  @override
  String checkinMoneyExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses',
      one: '1 dépense',
    );
    return 'sur $_temp0';
  }

  @override
  String checkinMoneyTop(String category, String amount) {
    return 'Plus grosse catégorie : $category ($amount)';
  }

  @override
  String checkinBudgetLeft(String amount, String month, String perDay) {
    return 'Il reste $amount d’ici la fin de $month, ≈ $perDay par jour';
  }

  @override
  String checkinBudgetLeftOnly(String amount, String month) {
    return 'Il reste $amount d’ici la fin de $month';
  }

  @override
  String checkinBudgetOver(String amount, String month) {
    return '$amount au-dessus de la limite pour $month';
  }

  @override
  String checkinBudgetUsedUp(String month) {
    return 'La limite pour $month est atteinte';
  }

  @override
  String get checkinGoalsHeadline => 'Où en sont tes objectifs';

  @override
  String checkinGoalDelta(String amount) {
    return '$amount cette semaine';
  }

  @override
  String checkinGoalProgress(int percent) {
    return '$percent % atteint';
  }

  @override
  String get checkinGoalReached => 'Objectif atteint';

  @override
  String get checkinGoalCrossed => 'Atteint cette semaine';

  @override
  String get checkinAheadHeadline => 'Un coup d’œil à la semaine à venir';

  @override
  String get checkinAheadEvents => 'Événements';

  @override
  String get checkinAheadPayments => 'Paiements à venir';

  @override
  String get checkinAheadItems => 'Éléments à échéance';

  @override
  String get checkinQuietTitle => 'Une semaine tranquille';

  @override
  String get checkinQuietBody =>
      'Pas grand-chose à signaler, et c’est très bien ainsi. Profite du calme.';

  @override
  String get checkinDoneTitle => 'Tout est à jour';

  @override
  String get checkinDoneBody => 'À dimanche prochain.';

  @override
  String get checkinNotificationTitle => 'Votre semaine partagée est prête';

  @override
  String get checkinNotificationTitleSolo => 'Ta semaine est prête';

  @override
  String get checkinNotificationBody =>
      'Prends deux minutes pour regarder en arrière et en avant.';

  @override
  String get notifWeeklyCheckin => 'Point hebdomadaire le dimanche';

  @override
  String get plusBenefitScan => 'Scan de reçus et de listes';

  @override
  String get plusBenefitReceipts => 'Archive des reçus et rappels de garantie';

  @override
  String get scanReceiptAction => 'Scanner un reçu';

  @override
  String get scanListAction => 'Scanner une liste';

  @override
  String get scanReading => 'Lecture…';

  @override
  String get scanReceiptFilledBoth =>
      'Montant et date remplis d’après le reçu. Vérifie-les avant d’enregistrer.';

  @override
  String get scanReceiptFilledAmount =>
      'Montant rempli d’après le reçu. Vérifie-le avant d’enregistrer.';

  @override
  String get scanReceiptNoTotal =>
      'Nous n’avons pas trouvé le total sur ce reçu. Saisis-le toi-même ; la photo reste avec la dépense.';

  @override
  String get scanListNoItems =>
      'Nous n’avons trouvé aucun article sur cette photo. Essaie avec une photo plus nette.';

  @override
  String get scanListReviewTitle => 'Articles trouvés';

  @override
  String get scanListReviewHint =>
      'Modifie ou décoche ce dont tu n’as pas besoin.';

  @override
  String scanListAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count articles',
      one: 'Ajouter 1 article',
    );
    return '$_temp0';
  }

  @override
  String get scanFeedbackQuestion => 'Le scan est-il juste ?';

  @override
  String get scanFeedbackThanks => 'Merci pour ton retour !';

  @override
  String get scanFeedbackGood => 'Oui, c’est juste';

  @override
  String get scanFeedbackBad => 'Non, ce n’est pas juste';

  @override
  String get scanFeedbackAddComment => 'Ajouter un commentaire';

  @override
  String get scanFeedbackEditComment => 'Modifier le commentaire';

  @override
  String get scanFeedbackCommentTitle => 'Dis-nous en plus';

  @override
  String get scanFeedbackCommentHint =>
      'Qu’est-ce qui allait ou pas ? Le magasin, l’écriture, la langue…';

  @override
  String get scanFeedbackSend => 'Envoyer';

  @override
  String get receiptAttachFailed =>
      'Enregistré, mais la photo du reçu n’a pas pu être jointe.';

  @override
  String get receiptPhotoLoadFailed =>
      'Impossible de charger cette photo. Vérifie ta connexion et réessaie.';

  @override
  String get receiptsTitle => 'Reçus';

  @override
  String get receiptsSearchHint => 'Rechercher un reçu';

  @override
  String get receiptsAllMonths => 'Tous les mois';

  @override
  String get receiptsMonthPickerTitle => 'Filtrer par mois';

  @override
  String get receiptsEmptyTitle => 'Aucun reçu pour l’instant';

  @override
  String get receiptsEmptyBody =>
      'Les photos jointes aux dépenses ou prises en scannant un reçu apparaîtront ici.';

  @override
  String get receiptsFilteredEmptyTitle => 'Aucun reçu correspondant';

  @override
  String get receiptsFilteredEmptyBody =>
      'Essaie d’effacer ta recherche ou tes filtres.';

  @override
  String get receiptsClearFilters => 'Effacer les filtres';

  @override
  String get receiptsOpenExpense => 'Ouvrir la dépense';

  @override
  String get warrantiesTitle => 'Garanties';

  @override
  String allWarrantiesRow(int count) {
    return 'Toutes les garanties ($count)';
  }

  @override
  String get allWarrantiesTitle => 'Toutes les garanties';

  @override
  String get warrantiesActiveSection => 'Actives';

  @override
  String get warrantiesExpiredSection => 'Expirées';

  @override
  String get warrantyEndsToday => 'Expire aujourd’hui';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours restants',
      one: '1 jour restant',
    );
    return '$_temp0';
  }

  @override
  String warrantyMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois restants',
      one: '1 mois restant',
    );
    return '$_temp0';
  }

  @override
  String warrantyYearsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans restants',
      one: '1 an restant',
    );
    return '$_temp0';
  }

  @override
  String get warrantyExpired => 'Expirée';

  @override
  String get warrantyChip => 'Garantie';

  @override
  String warrantyUntil(String date) {
    return 'Garantie jusqu’au $date';
  }

  @override
  String get warrantyPickerTitle => 'Garantie';

  @override
  String get warrantyPreset1Year => '1 an';

  @override
  String get warrantyPreset2Years => '2 ans';

  @override
  String get warrantyPreset3Years => '3 ans';

  @override
  String get warrantyPickDate => 'Choisir une date';

  @override
  String get warrantyRemove => 'Supprimer la garantie';

  @override
  String get warrantyNotificationTitle => 'La garantie expire bientôt';

  @override
  String warrantyNotificationBody(String title, String date) {
    return 'La garantie de $title expire le $date';
  }

  @override
  String get categoryActionRename => 'Renommer';

  @override
  String get categoryActionSetBudget => 'Définir un budget mensuel';

  @override
  String get categoryActionEditBudget => 'Modifier le budget mensuel';

  @override
  String get categoryActionDelete => 'Supprimer';

  @override
  String categoryBudgetSheetTitle(String category) {
    return 'Budget pour $category';
  }

  @override
  String get categoryBudgetRemove => 'Supprimer le budget';

  @override
  String get categoryBudgetsTitle => 'Budgets par catégorie';

  @override
  String get categoryBudgetsSeeAll => 'Tout voir';

  @override
  String categoryBudgetPreviewLeft(String category, String amount) {
    return '$category : encore $amount ce mois-ci';
  }

  @override
  String categoryBudgetPreviewLeftAfter(String category, String amount) {
    return '$category : encore $amount après ça';
  }

  @override
  String categoryBudgetPreviewOver(String category, String amount) {
    return '$category : dépassé de $amount';
  }

  @override
  String get categoryBudgetAlertTitle => 'Alerte budget';

  @override
  String categoryBudgetAlert80(String category) {
    return '$category : 80 % du budget mensuel utilisé';
  }

  @override
  String categoryBudgetAlert100(String category) {
    return '$category : 100 % du budget mensuel atteint';
  }

  @override
  String get notifBudgetAlerts => 'Alertes de budget';

  @override
  String get trendsTitle => 'Tendances';

  @override
  String get trendsRange6 => '6 mois';

  @override
  String get trendsRange12 => '12 mois';

  @override
  String get trendsAllCategories => 'Toutes';

  @override
  String trendsMoreThanAverage(String amount, int months) {
    return '$amount de plus que votre moyenne sur $months mois';
  }

  @override
  String trendsLessThanAverage(String amount, int months) {
    return '$amount de moins que votre moyenne sur $months mois';
  }

  @override
  String trendsSameAsAverage(int months) {
    return 'Pile dans votre moyenne sur $months mois';
  }

  @override
  String trendsAverageLabel(String amount) {
    return 'Moy. $amount';
  }

  @override
  String trendsEmptyCaption(int months) {
    return 'Aucune dépense sur les $months derniers mois';
  }

  @override
  String trendsBarSemantics(String month, String amount) {
    return '$month : $amount';
  }

  @override
  String get exportTransactionsAction => 'Exporter les transactions';

  @override
  String get exportRangeThisMonth => 'Ce mois-ci';

  @override
  String get exportRangeLast3Months => '3 derniers mois';

  @override
  String get exportRangeThisYear => 'Cette année';

  @override
  String get exportRangeEverything => 'Tout';

  @override
  String get exportFailed =>
      'Impossible de créer le fichier d’export. Réessaie.';

  @override
  String get csvColDate => 'Date';

  @override
  String get csvColType => 'Type';

  @override
  String get csvColCategory => 'Catégorie';

  @override
  String get csvColNote => 'Titre / Note';

  @override
  String get csvColAmount => 'Montant';

  @override
  String get csvColCurrency => 'Devise';

  @override
  String get csvColPaidBy => 'Payé par';

  @override
  String get csvColFund => 'Objectif';

  @override
  String get csvColReceipt => 'Reçu';

  @override
  String get csvColWarrantyUntil => 'Garantie jusqu’au';

  @override
  String get csvTypeExpense => 'Dépense';

  @override
  String get csvTypeIncome => 'Revenu';

  @override
  String get csvTypeFundDeposit => 'Versement sur un objectif';

  @override
  String get csvTypeFundWithdrawal => 'Retrait d’un objectif';

  @override
  String get csvYes => 'Oui';

  @override
  String get csvNo => 'Non';

  @override
  String get trendsTooNewCaption => 'Votre tendance se dessine au fil des mois';

  @override
  String get phoneExportNewCalendarNotGoogle =>
      'N\'apparaît pas dans Google Agenda. Pour les y voir, choisis un agenda Google ci-dessous.';

  @override
  String phoneExportNotInGoogle(String name) {
    return 'Les événements Oboje vont dans « $name », que Google Agenda n\'affiche pas. Utilise un agenda Google pour les voir aussi là-bas.';
  }

  @override
  String get phoneExportMoveToGoogle => 'Utiliser un agenda Google';

  @override
  String get calendarSyncTooltip => 'Synchroniser avec ton agenda';

  @override
  String get calendarSyncSheetTitle => 'Synchro de l\'agenda';

  @override
  String get calendarSyncSheetHint =>
      'Affiche les agendas de ton téléphone dans Oboje et ajoute les événements Oboje à Google, iCloud ou un autre agenda de ce téléphone. Les modifications faites là-bas reviennent dans Oboje.';
}
