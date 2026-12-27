// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Oboje';

  @override
  String get tabHome => 'Start';

  @override
  String get tabLists => 'Listen';

  @override
  String get tabFinance => 'Geld';

  @override
  String get tabCalendar => 'Kalender';

  @override
  String get emptyHomeTitle => 'Alles bereit';

  @override
  String get emptyHomeBody =>
      'Füge mit dem Plus-Button eine Liste, eine Ausgabe oder einen Termin hinzu.';

  @override
  String get quickAddTitle => 'Hinzufügen';

  @override
  String get quickAddExpense => 'Ausgabe';

  @override
  String get quickAddExpenseHint => 'Betrag, Kategorie, wer bezahlt hat';

  @override
  String get quickAddListItem => 'Listeneintrag';

  @override
  String get quickAddListItemHint => 'In eine deiner Listen';

  @override
  String get quickAddEvent => 'Termin';

  @override
  String get quickAddEventHint => 'Datum, Uhrzeit, optional anheften';

  @override
  String get emptyListsTitle => 'Noch keine Listen';

  @override
  String get emptyListsBody =>
      'Erstelle eine, und sie erscheint auch auf dem Handy deines Partners.';

  @override
  String get emptyListsBodySolo =>
      'Erstelle eine und fang an, Dinge abzuhaken.';

  @override
  String get emptyListsAction => 'Neue Liste';

  @override
  String get listsTitle => 'Listen';

  @override
  String get newList => 'Neue Liste';

  @override
  String get listName => 'Listenname';

  @override
  String get listTypeLabel => 'Typ';

  @override
  String get listTypeSimple => 'Einfach';

  @override
  String get listTypeSimpleHint => 'Schnelle Checkliste';

  @override
  String get listTypeComplex => 'Detailliert';

  @override
  String get listTypeComplexHint => 'Notizen, Fotos, Kosten, Fristen';

  @override
  String get templateStartFrom => 'Mit einer Vorlage starten';

  @override
  String templateItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get templateGroceries => 'Wocheneinkauf';

  @override
  String get templateGroceriesItems =>
      'Milch|Brot|Eier|Obst|Gemüse|Kaffee|Nudeln|Käse|Toilettenpapier';

  @override
  String get templateTrip => 'Reisegepäck';

  @override
  String get templateTripItems =>
      'Reisepässe|Ladekabel|Zahnbürsten|Medikamente|Sonnenbrillen|Badesachen|Reiseadapter|Snacks für unterwegs|Etwas zum Lesen';

  @override
  String get templateHosting => 'Gäste zum Essen';

  @override
  String get templateHostingItems =>
      'Menü planen|Getränke|Snacks|Eiswürfel|Wohnzimmer aufräumen|Extra Stühle|Playlist|Kerzen';

  @override
  String get templateGifts => 'Geschenkideen';

  @override
  String get templateGiftsItems =>
      'Ein Buch, das gefällt|Konzert- oder Theaterkarten|Etwas Kuscheliges zum Anziehen|Ein gemeinsamer Ausflug|Etwas fürs Zuhause|Eine handgeschriebene Karte';

  @override
  String get templateMoving => 'Umzug';

  @override
  String get templateMovingItems =>
      'Umzugsfirma buchen|Kartons und Klebeband|Jeden Karton beschriften|Adresse ändern|Internet ummelden|Zählerstände ablesen|Alte Wohnung putzen|Schlüssel abgeben';

  @override
  String get templateCleaning => 'Frühjahrsputz';

  @override
  String get templateCleaningItems =>
      'Fenster|Kühlschrank|Backofen|Kleiderschränke|Unter den Betten|Balkon|Vorhänge|Badfliesen';

  @override
  String get create => 'Erstellen';

  @override
  String itemsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count übrig',
      one: '1 übrig',
      zero: 'Alles erledigt',
    );
    return '$_temp0';
  }

  @override
  String itemsDone(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String estimatedSuffix(String amount) {
    return 'ca. $amount';
  }

  @override
  String get listDeleted => 'Liste gelöscht';

  @override
  String get undo => 'Rückgängig';

  @override
  String get addItem => 'Eintrag hinzufügen';

  @override
  String get doneSection => 'Erledigt';

  @override
  String sharedWith(String name) {
    return 'geteilt mit $name';
  }

  @override
  String get sharedWithPartner => 'mit deinem Partner geteilt';

  @override
  String get renameList => 'Liste umbenennen';

  @override
  String get deleteList => 'Liste löschen';

  @override
  String deleteListConfirm(String name) {
    return '„$name“ löschen? Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get itemDeleted => 'Eintrag gelöscht';

  @override
  String get photos => 'Fotos';

  @override
  String get addPhoto => 'Foto hinzufügen';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get chooseFromLibrary => 'Aus Fotomediathek wählen';

  @override
  String get removePhoto => 'Foto entfernen';

  @override
  String dueLabel(String date) {
    return 'fällig $date';
  }

  @override
  String get emptyFinanceTitle => 'Keine Ausgaben in diesem Monat';

  @override
  String get emptyFinanceBody =>
      'Tippe auf +, um in drei Sekunden eine hinzuzufügen.';

  @override
  String get emptyFinanceAction => 'Ausgabe hinzufügen';

  @override
  String get emptyCalendarTitle => 'Nichts geplant';

  @override
  String get emptyCalendarBody =>
      'Trag einen Termin ein, den ihr beide nicht vergessen solltet.';

  @override
  String get emptyCalendarBodySolo =>
      'Trag einen Termin ein, den du nicht vergessen willst.';

  @override
  String get emptyCalendarAction => 'Neuer Termin';

  @override
  String get syncWaiting => 'Warten auf Synchronisierung';

  @override
  String get syncError =>
      'Einige Änderungen konnten nicht gespeichert werden. Wir versuchen es weiter.';

  @override
  String get offlineBar => 'Offline · Änderungen werden später synchronisiert';

  @override
  String get welcomeTagline =>
      'Produktiv zu zweit. Listen, Geld und Pläne an einem Ort.';

  @override
  String get continueWithApple => 'Weiter mit Apple';

  @override
  String get continueWithGoogle => 'Weiter mit Google';

  @override
  String get continueWithEmail => 'Weiter mit E-Mail';

  @override
  String get termsCaptionLead => 'Wenn du fortfährst, stimmst du den ';

  @override
  String get termsCaptionTerms => 'Nutzungsbedingungen';

  @override
  String get termsCaptionJoin => ' und der ';

  @override
  String get termsCaptionPrivacy => 'Datenschutzerklärung';

  @override
  String get termsCaptionEnd => ' zu.';

  @override
  String get legalLinkFailed =>
      'Die Seite konnte nicht geöffnet werden. Bitte versuche es erneut.';

  @override
  String get emailAuthTitle => 'E-Mail';

  @override
  String get emailAuthSubtitle =>
      'Melde dich an oder erstelle ein Konto für euch zwei.';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signUp => 'Registrieren';

  @override
  String get createAccount => 'Konto erstellen';

  @override
  String get emailHint => 'E-Mail';

  @override
  String get passwordHint => 'Passwort';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get resetEmailSent => 'Schau in dein Postfach.';

  @override
  String get invalidEmail => 'Gib eine gültige E-Mail-Adresse ein';

  @override
  String get passwordTooShort => 'Das Passwort muss mindestens 8 Zeichen haben';

  @override
  String get continueLabel => 'Weiter';

  @override
  String get profileSetupTitle => 'Dein Profil einrichten';

  @override
  String get profileSetupNameHint => 'Dein Name';

  @override
  String get profilePhotoChange => 'Foto ändern';

  @override
  String get profilePhotoRemove => 'Foto entfernen';

  @override
  String get profileNameRequired => 'Bitte gib deinen Namen ein';

  @override
  String get genericError =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get pairingTitle => 'Partner einladen';

  @override
  String get pairingInviteSubtitle =>
      'Teile diesen Code mit deinem Partner. Sobald er eingegeben ist, seht ihr beide alles hier. Er gilt 24 Stunden.';

  @override
  String pairingExpiresCaption(String date) {
    return 'Läuft ab: $date';
  }

  @override
  String get pairingNewCode => 'Abgelaufen. Neuen Code holen';

  @override
  String get pairingShareInvite => 'Einladung teilen';

  @override
  String get pairingCopyCode => 'Code kopieren';

  @override
  String pairingInviteMessage(String appName, String code) {
    return 'Komm zu mir in $appName! Hier gibt es die App: https://oboje.app/get\nDann wähle „Ich habe einen Code“ und gib $code ein.';
  }

  @override
  String get pairingCodeCopied => 'Code kopiert';

  @override
  String get pairingHaveCode => 'Ich habe einen Code';

  @override
  String get pairingShowMyCode => 'Meinen Code zeigen';

  @override
  String get pairingContinueSolo => 'Allein weitermachen';

  @override
  String get pairingCurrencyPickerTitle => 'Währung wählen';

  @override
  String get currencyPickerSearchHint => 'Nach Code, Name oder Symbol suchen';

  @override
  String get currencyPickerCommon => 'Häufig';

  @override
  String get currencyPickerAll => 'Alle Währungen';

  @override
  String get currencyPickerNoResults => 'Keine Währung gefunden';

  @override
  String get pairingEnterSubtitle =>
      'Gib den 6-stelligen Code ein, den du bekommen hast.';

  @override
  String get pairingConnect => 'Verbinden';

  @override
  String get pairingInvalidCode => 'Dieser Code ist ungültig';

  @override
  String get pairingExpired => 'Dieser Code ist abgelaufen';

  @override
  String get pairingOwnCode => 'Das ist dein eigener Code';

  @override
  String get pairingAlreadyPaired => 'Du bist bereits verbunden';

  @override
  String get pairingCurrencyMismatch =>
      'Dein Bereich und der deines Partners nutzen unterschiedliche Währungen, deshalb kann dein Geld nicht mitkommen. Du kannst stattdessen neu anfangen.';

  @override
  String get pairingSyncIncomplete =>
      'Deine Änderungen konnten noch nicht gesendet werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get pairingUnknownError =>
      'Etwas ist schiefgelaufen. Versuche es erneut.';

  @override
  String get guestStart => 'Ohne Konto starten';

  @override
  String get guestOrSignIn => 'oder anmelden';

  @override
  String get guestAccountTitle => 'Erstelle dein Konto';

  @override
  String get guestAccountBodyInvite =>
      'Um jemanden einzuladen, brauchst du ein Konto. Deine Listen, dein Geld und deine Termine kommen mit.';

  @override
  String get guestAccountBodyPlus =>
      'Für Oboje Plus brauchst du ein Konto. Deine Listen, dein Geld und deine Termine kommen mit.';

  @override
  String get guestAccountBodySettings =>
      'Deine Listen, dein Geld und deine Termine kommen mit und bleiben sicher, falls du dieses Handy verlierst.';

  @override
  String get guestDataTitle => 'Deine Einträge von diesem Handy hinzufügen?';

  @override
  String get guestDataBody =>
      'Dieses Konto hat schon einen Bereich. Wir können deine Listen, dein Geld und deine Termine dort hinzufügen. Alle in diesem Bereich sehen sie dann.';

  @override
  String guestDataMoneyStays(String currency) {
    return 'Deine Ausgaben und Einnahmen können nicht hinzugefügt werden, weil dieser Bereich $currency verwendet. Sie werden gelöscht.';
  }

  @override
  String get guestDataBring => 'Hinzufügen';

  @override
  String get guestDataLeave => 'Löschen';

  @override
  String get guestDataLeaveConfirmBody =>
      'Was du vor dem Anmelden auf diesem Handy eingetragen hast, wird gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get settingsGuestTitle => 'Noch kein Konto';

  @override
  String get settingsGuestHint =>
      'Alles ist nur auf diesem Handy. Erstelle ein Konto, um es zu sichern und zu teilen.';

  @override
  String get settingsGuestAccount => 'Konto erstellen oder anmelden';

  @override
  String get settingsGuestErase => 'Alles auf diesem Handy löschen';

  @override
  String get settingsGuestEraseTitle => 'Alles löschen?';

  @override
  String get settingsGuestEraseBody =>
      'Deine Listen, dein Geld und deine Termine werden von diesem Handy gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get settingsGuestEraseConfirm => 'Löschen';

  @override
  String get bringDataTitle =>
      'Deine Listen, dein Geld und deine Termine in den gemeinsamen Bereich mitnehmen?';

  @override
  String get bringDataBody =>
      'Alles, was du allein angelegt hast, zieht um und ihr seht es beide. Oder du fängst neu an: deine eigenen Listen, dein Geld und deine Termine werden beiseitegelegt und kommen zurück, falls ihr die Verbindung jemals trennt.';

  @override
  String get bringDataBring => 'Mitnehmen';

  @override
  String get bringDataFresh => 'Neu anfangen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsProfileSection => 'PROFIL';

  @override
  String get settingsPartnerSection => 'PARTNER';

  @override
  String get settingsInvitePartner => 'Partner einladen';

  @override
  String get settingsInvitePartnerHint =>
      'Teile einen Code, um gemeinsam zu planen';

  @override
  String get settingsPartnershipSection => 'VERBINDUNG';

  @override
  String get settingsSpaceSection => 'DEIN BEREICH';

  @override
  String get settingsAccountSection => 'KONTO';

  @override
  String get settingsAppearanceSection => 'DARSTELLUNG';

  @override
  String get settingsLegalSection => 'RECHTLICHES';

  @override
  String get settingsTerms => 'Nutzungsbedingungen';

  @override
  String get settingsPrivacy => 'Datenschutzerklärung';

  @override
  String get settingsAnalytics => 'Anonyme Nutzungsdaten teilen';

  @override
  String get settingsAnalyticsHint =>
      'Hilft uns zu sehen, welche Funktionen genutzt werden. Keine Werbung, nichts, was du schreibst, keine Geräte-IDs.';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsHaptics => 'Haptisches Feedback';

  @override
  String get settingsPhoneCalendars => 'Handy-Kalender';

  @override
  String get settingsPhoneCalendarsHint =>
      'Zeige Termine aus den Kalendern deines Handys neben euren gemeinsamen an. Sie bleiben auf diesem Handy und werden nie geteilt.';

  @override
  String get settingsPhoneCalendarsDenied =>
      'Oboje hat keinen Zugriff auf deine Kalender. Du kannst das jederzeit in den Einstellungen deines Handys erlauben.';

  @override
  String get settingsPhoneCalendarsOpenSettings => 'Einstellungen öffnen';

  @override
  String get settingsPhoneCalendarsPick => 'Anzuzeigende Kalender';

  @override
  String get settingsPhoneCalendarsNone =>
      'Keine Kalender auf diesem Handy gefunden.';

  @override
  String get phoneExport => 'Oboje-Termine in meinen Kalender eintragen';

  @override
  String get phoneExportHint =>
      'Deine Termine erscheinen im Kalender deines Handys und bleiben in beide Richtungen synchron.';

  @override
  String get phoneExportExplainerTitle =>
      'Deine Oboje-Termine in deinem Kalender';

  @override
  String get phoneExportExplainerShared =>
      'Oboje trägt eure gemeinsamen Termine und deine eigenen „Nur ich“-Termine in einen Kalender auf diesem Handy ein. Die „Nur ich“-Termine deines Partners bleiben privat.';

  @override
  String get phoneExportExplainerBothWays =>
      'Ändere dort Titel, Zeit oder Ort, und Oboje aktualisiert es für euch beide. Löschst du dort einen Termin, wird er auch in Oboje gelöscht – mit einem Moment zum Rückgängigmachen.';

  @override
  String get phoneExportExplainerOff =>
      'Schalte es jederzeit aus, und Oboje nimmt seine Termine wieder aus deinem Kalender.';

  @override
  String get phoneExportContinue => 'Weiter';

  @override
  String get phoneExportPickTitle => 'Kalender wählen';

  @override
  String get phoneExportNewCalendar => 'Neuer Kalender „Oboje“';

  @override
  String get phoneExportNewCalendarHint => 'Hält die Oboje-Termine beisammen';

  @override
  String get phoneExportNewCalendarLocal => 'Nur auf diesem Handy';

  @override
  String get phoneExportUseCalendar => 'Diesen Kalender verwenden';

  @override
  String get phoneExportCreateFailed =>
      'Dieses Handy konnte keinen neuen Kalender anlegen. Wähle stattdessen einen deiner Kalender.';

  @override
  String get phoneExportUnavailable =>
      'In diesen Kalender können keine Termine eingetragen werden. Wähle einen anderen.';

  @override
  String get phoneExportAccountLocal => 'Auf diesem Handy';

  @override
  String get phoneExportAccountOther => 'Andere';

  @override
  String phoneExportStatus(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Termine',
      one: '1 Termin',
    );
    return 'Kalender: $name · $_temp0';
  }

  @override
  String phoneExportSynced(String time) {
    return 'synchronisiert $time';
  }

  @override
  String get phoneExportSyncing => 'Wird synchronisiert…';

  @override
  String get phoneExportSyncNow => 'Jetzt synchronisieren';

  @override
  String get phoneExportChangeHint => 'Anderen Kalender wählen';

  @override
  String get phoneExportPausedMassDelete =>
      'Pausiert: Viele Oboje-Termine sind auf einmal aus deinem Kalender verschwunden. In Oboje wurde nichts gelöscht.';

  @override
  String get phoneExportPausedCalendarMissing =>
      'Pausiert: Der Kalender, den Oboje genutzt hat, ist weg. Wähle einen anderen, um weiterzumachen.';

  @override
  String get phoneExportPausedPermission =>
      'Pausiert: Oboje kann deinen Kalender nicht mehr erreichen.';

  @override
  String get phoneExportResume => 'Wieder eintragen';

  @override
  String get phoneExportChooseCalendar => 'Kalender wählen';

  @override
  String get phoneExportAllowAccess => 'Zugriff erlauben';

  @override
  String get phoneExportPlusLapsed =>
      'Wartet auf Plus. Deine Termine bleiben so in deinem Kalender, wie sie sind.';

  @override
  String get phoneExportNeedsAccess =>
      'Oboje braucht vollen Zugriff auf deine Kalender, um Termine einzutragen. Du kannst ihn in den Einstellungen deines Handys erlauben.';

  @override
  String get phoneExportRemoved =>
      'Die Oboje-Termine wurden aus deinem Kalender entfernt.';

  @override
  String phoneExportDeletedInPhone(String title) {
    return '„$title“ wurde im Kalender deines Handys gelöscht';
  }

  @override
  String get phoneExportBannerTitle => 'Kalendersynchronisierung pausiert';

  @override
  String get phoneExportBannerReview => 'Ansehen';

  @override
  String get fromYourPhone => 'Von deinem Handy';

  @override
  String get deviceEventOpen => 'Im Kalender öffnen';

  @override
  String get deviceEventNoTitle => '(Ohne Titel)';

  @override
  String get deviceEventReadOnlyNote =>
      'Nur du siehst das. Bearbeite es in deiner Kalender-App.';

  @override
  String get settingsDisconnect => 'Trennen';

  @override
  String settingsDisconnectConfirmTitle(String name) {
    return 'Von $name trennen?';
  }

  @override
  String get settingsDisconnectConfirmBody =>
      'Eure gemeinsamen Listen, Ausgaben und Termine bleiben zurück und werden keinem von euch mehr angezeigt. Ihr geht beide zurück in euren eigenen Bereich.';

  @override
  String get settingsCancel => 'Abbrechen';

  @override
  String settingsConnectedSince(String date) {
    return 'Verbunden seit $date';
  }

  @override
  String get settingsCurrencyLabel => 'Währung';

  @override
  String get settingsSignOut => 'Abmelden';

  @override
  String get settingsSignOutUnsyncedTitle =>
      'Mit nicht synchronisierten Änderungen abmelden?';

  @override
  String settingsSignOutUnsyncedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Änderungen wurden noch nicht synchronisiert und gehen verloren, wenn du dich abmeldest.',
      one: '1 Änderung wurde noch nicht synchronisiert und geht verloren, wenn du dich abmeldest.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSignOutAnyway => 'Trotzdem abmelden';

  @override
  String get settingsDeleteAccount => 'Konto löschen';

  @override
  String get settingsDeleteAccountTitle => 'Dein Konto löschen?';

  @override
  String settingsDeleteAccountBody(String appName) {
    return 'Dadurch werden dein $appName-Konto und dein Profil endgültig gelöscht und du wirst auf allen Geräten abgemeldet. Das lässt sich nicht rückgängig machen.\n\nDein Partner behält den gemeinsamen Bereich mit allen Listen, Ausgaben und Terminen als seinen eigenen. Was nur für dich war, wird gelöscht.\n\nÄnderungen, die noch nicht synchronisiert wurden, gehen möglicherweise verloren.';
  }

  @override
  String settingsDeleteAccountBodySolo(String appName) {
    return 'Dadurch werden dein $appName-Konto und dein Profil endgültig gelöscht und du wirst auf allen Geräten abgemeldet. Das lässt sich nicht rückgängig machen.\n\nDeine Listen, Ausgaben, Termine und Anhänge werden innerhalb von 30 Tagen gelöscht.\n\nÄnderungen, die noch nicht synchronisiert wurden, gehen möglicherweise verloren.';
  }

  @override
  String settingsDeleteAccountTypeHint(String phrase) {
    return 'Tippe $phrase zum Bestätigen';
  }

  @override
  String get settingsDeleteAccountPhrase => 'LÖSCHEN';

  @override
  String get settingsDeleteAccountConfirm => 'Mein Konto löschen';

  @override
  String get settingsDeleteAccountOffline =>
      'Du bist offline. Verbinde dich mit dem Internet, um dein Konto zu löschen. Es wurde nichts gelöscht.';

  @override
  String get settingsDeleteAccountFailed =>
      'Dein Konto konnte nicht gelöscht werden. Es wurde nichts gelöscht. Bitte versuche es erneut.';

  @override
  String settingsVersion(String version) {
    return 'Oboje $version';
  }

  @override
  String get description => 'Beschreibung';

  @override
  String get descriptionHint => 'Notizen, Größe, Farbe …';

  @override
  String get link => 'Link';

  @override
  String get linkHint => 'Link einfügen';

  @override
  String get copied => 'Kopiert';

  @override
  String get dueDate => 'Fälligkeitsdatum';

  @override
  String get noDueDate => 'Kein Fälligkeitsdatum';

  @override
  String get estimatedCost => 'Geschätzte Kosten';

  @override
  String get assignedTo => 'Zugewiesen an';

  @override
  String get assigneeMe => 'Du';

  @override
  String get assigneePartner => 'Partner';

  @override
  String get formerPartner => 'Früherer Partner';

  @override
  String get assigneeNobody => 'Niemand';

  @override
  String get markPurchased => 'Als gekauft markieren';

  @override
  String get purchased => 'Gekauft';

  @override
  String get undoPurchase => 'Rückgängig';

  @override
  String get purchasedSnack => 'Zu deinen Käufen hinzugefügt';

  @override
  String get addExpense => 'Ausgabe hinzufügen';

  @override
  String get save => 'Speichern';

  @override
  String get quickAddItemTitle => 'Eintrag hinzufügen';

  @override
  String get add => 'Hinzufügen';

  @override
  String get comingSoon => 'Bald verfügbar';

  @override
  String get createListFirst => 'Erstelle zuerst eine Liste';

  @override
  String itemAddedTo(String list) {
    return 'Zu $list hinzugefügt';
  }

  @override
  String get addTransactionTitle => 'Buchung hinzufügen';

  @override
  String get addIncome => 'Einnahme hinzufügen';

  @override
  String get addToFund => 'Zum Sparziel';

  @override
  String get withdrawFromFund => 'Entnehmen';

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String get closeLabel => 'Schließen';

  @override
  String get deleteTransactionAction => 'Buchung löschen';

  @override
  String get deleteTransactionConfirmTitle => 'Diese Buchung löschen?';

  @override
  String get deleteTransactionConfirmBody =>
      'Sie wird für euch beide entfernt.';

  @override
  String get discardExpenseTitle => 'Diese Ausgabe verwerfen?';

  @override
  String get discardEntryTitle => 'Diese Eingabe verwerfen?';

  @override
  String get discardEventTitle => 'Diesen Termin verwerfen?';

  @override
  String get discardEntryBody => 'Deine Eingaben gehen verloren.';

  @override
  String get discardAction => 'Verwerfen';

  @override
  String get keepEditingAction => 'Weiter bearbeiten';

  @override
  String get numpadDecimal => 'Dezimaltrennzeichen';

  @override
  String get titleFieldHint => 'Wofür?';

  @override
  String chipPaidBy(String name) {
    return 'Bezahlt von $name';
  }

  @override
  String get chipPaidByYou => 'Von dir bezahlt';

  @override
  String get paidByYou => 'von dir bezahlt';

  @override
  String get chipDateYesterday => 'Gestern';

  @override
  String get chipDatePick => 'Datum wählen';

  @override
  String get chipDone => 'Fertig';

  @override
  String get chipPaidByTitle => 'Bezahlt von';

  @override
  String get chipDateTitle => 'Datum';

  @override
  String get chipCategoryTitle => 'Kategorie';

  @override
  String get chipFundTitle => 'Sparziel';

  @override
  String amountSemanticsEmpty(String currency) {
    return 'Betrag, null $currency';
  }

  @override
  String amountSemanticsWhole(int whole, String currency) {
    return 'Betrag, $whole $currency';
  }

  @override
  String amountSemanticsFraction(
    int whole,
    String currency,
    int fraction,
    String unit,
  ) {
    return 'Betrag, $whole $currency und $fraction $unit';
  }

  @override
  String get fractionUnitCents => 'Cent';

  @override
  String get fractionUnitThousandths => 'Tausendstel';

  @override
  String get typeExpense => 'Ausgabe';

  @override
  String get typeIncome => 'Einnahme';

  @override
  String get typeFund => 'Sparziel';

  @override
  String get payerMe => 'Du';

  @override
  String get payerShared => 'Gemeinsam';

  @override
  String get today => 'Heute';

  @override
  String get note => 'Notiz';

  @override
  String get noteHint => 'Notiz hinzufügen';

  @override
  String get receipt => 'Beleg';

  @override
  String get addReceipt => 'Beleg hinzufügen';

  @override
  String get hasReceipt => 'Mit Beleg';

  @override
  String get chooseCategory => 'Kategorie wählen';

  @override
  String get chooseFund => 'Sparziel wählen';

  @override
  String get transactionSaved => 'Buchung gespeichert';

  @override
  String get editTransactionTitle => 'Buchung bearbeiten';

  @override
  String get transactionDeleted => 'Buchung gelöscht';

  @override
  String get financeTitle => 'Geld';

  @override
  String monthSpend(String month) {
    return 'AUSGABEN $month';
  }

  @override
  String get segmentTransactions => 'Buchungen';

  @override
  String get segmentFunds => 'Sparziele';

  @override
  String get filterAll => 'Alle';

  @override
  String get todayLabel => 'HEUTE';

  @override
  String get yesterdayLabel => 'GESTERN';

  @override
  String paidBy(String name) {
    return 'bezahlt von $name';
  }

  @override
  String get newFund => 'Neues Sparziel';

  @override
  String get editFund => 'Sparziel bearbeiten';

  @override
  String get deleteFund => 'Sparziel löschen';

  @override
  String get fundNotEmpty =>
      'Entnimm das Guthaben bis auf null, bevor du dieses Sparziel löschst.';

  @override
  String get fundInUse =>
      'Dieses Sparziel wird von einer Dauerbuchung verwendet';

  @override
  String get insufficientFunds => 'Nicht genug in diesem Sparziel.';

  @override
  String availableBalance(String amount) {
    return 'Verfügbar: $amount';
  }

  @override
  String get fundName => 'Name des Sparziels';

  @override
  String get fundTarget => 'Zielbetrag';

  @override
  String get fundDeadlineLabel => 'Frist';

  @override
  String get fundGoalTitle => 'Ziel';

  @override
  String get fundGoalOptional => 'Optional';

  @override
  String get fundIconTitle => 'Symbol';

  @override
  String get fundByTitle => 'Bis';

  @override
  String get fundClear => 'Zurücksetzen';

  @override
  String fundSaveMonthly(String amount, String month) {
    return 'Spare $amount im Monat, um es bis $month zu schaffen';
  }

  @override
  String get fundDatePassed => 'Das Zieldatum ist vorbei';

  @override
  String fundDeadline(String date) {
    return 'bis $date';
  }

  @override
  String fundOf(String current, String target) {
    return '$current von $target';
  }

  @override
  String get goalReached => 'Ziel erreicht';

  @override
  String toGo(String amount) {
    return 'noch $amount';
  }

  @override
  String get fundBalanceLabel => 'GUTHABEN';

  @override
  String get deposit => 'Einzahlen';

  @override
  String get withdraw => 'Entnehmen';

  @override
  String get history => 'Verlauf';

  @override
  String get emptyFundsTitle => 'Noch keine Sparziele';

  @override
  String get emptyFundsBody =>
      'Erstelle eins, um gemeinsam auf etwas hinzusparen.';

  @override
  String get emptyFundsBodySolo => 'Erstelle eins, um auf etwas hinzusparen.';

  @override
  String get recurringTitle => 'Dauerbuchungen';

  @override
  String get newRecurring => 'Neue Dauerbuchung';

  @override
  String get editRecurring => 'Dauerbuchung bearbeiten';

  @override
  String get frequencyWeekly => 'Wöchentlich';

  @override
  String get frequencyMonthly => 'Monatlich';

  @override
  String get frequencyYearly => 'Jährlich';

  @override
  String nextRun(String date) {
    return 'nächste: $date';
  }

  @override
  String get firstRun => 'Erste Buchung';

  @override
  String get ruleDeleted => 'Dauerbuchung gelöscht';

  @override
  String get emptyRecurringTitle => 'Noch keine Dauerbuchungen';

  @override
  String get emptyRecurringBody =>
      'Richte eine ein für Rechnungen und Überweisungen, die sich jede Woche, jeden Monat oder jedes Jahr wiederholen.';

  @override
  String get recurringSubscription => 'Abo';

  @override
  String get recurringSubscriptionHint => 'Streaming, Apps, Mitgliedschaften';

  @override
  String get recurringSectionSubscriptions => 'Abos';

  @override
  String get recurringSectionBills => 'Rechnungen';

  @override
  String get recurringSectionIncome => 'Einnahmen und Sparen';

  @override
  String get recurringEveryMonth => 'Geht jeden Monat raus';

  @override
  String recurringPerMonth(String amount) {
    return '$amount im Monat';
  }

  @override
  String recurringPerYear(String amount) {
    return '$amount im Jahr';
  }

  @override
  String recurringSubscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abos',
      one: '1 Abo',
    );
    return '$_temp0';
  }

  @override
  String get recurringDueToday => 'heute';

  @override
  String get recurringDueTomorrow => 'morgen';

  @override
  String recurringDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Tagen',
      one: 'in 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get recurringPaused => 'Pausiert';

  @override
  String recurringEntryActive(int count) {
    return '$count aktiv';
  }

  @override
  String get recurringEntryEmpty => 'Miete, Abos und mehr hinzufügen';

  @override
  String get categoriesTitle => 'Kategorien';

  @override
  String get categoryName => 'Kategoriename';

  @override
  String get newCategory => 'Neue Kategorie';

  @override
  String get renameCategory => 'Kategorie umbenennen';

  @override
  String get categoryInUse =>
      'Diese Kategorie wird von einer Buchung verwendet und kann nicht gelöscht werden.';

  @override
  String get categoryDeleted => 'Kategorie gelöscht';

  @override
  String get kindExpense => 'Ausgabe';

  @override
  String get kindIncome => 'Einnahme';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get todayGroup => 'HEUTE';

  @override
  String get thisWeekGroup => 'DIESE WOCHE';

  @override
  String get laterGroup => 'SPÄTER';

  @override
  String get earlier => 'Früher';

  @override
  String get allDay => 'Ganztägig';

  @override
  String get newEvent => 'Neuer Termin';

  @override
  String get editEvent => 'Termin bearbeiten';

  @override
  String get eventTitleHint => 'Titel des Termins';

  @override
  String get location => 'Ort';

  @override
  String get locationHint => 'Ort';

  @override
  String get reminder => 'Erinnerung';

  @override
  String get reminderNone => 'Keine';

  @override
  String get reminder15m => '15 Min.';

  @override
  String get reminder1h => '1 Std.';

  @override
  String get reminder1d => '1 Tag';

  @override
  String get reminder1w => '1 Woche';

  @override
  String get noReminder => 'Keine Erinnerung';

  @override
  String remindBefore(String label) {
    return '$label vorher erinnern';
  }

  @override
  String reminderBody(String label, String time) {
    return 'in $label · $time';
  }

  @override
  String get pinCountdown => 'Countdown auf Start anheften';

  @override
  String get showCountdownOnHome => 'Countdown auf Start zeigen';

  @override
  String get deleteEvent => 'Termin löschen';

  @override
  String deleteEventConfirm(String title) {
    return '„$title“ löschen? Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get eventDeleted => 'Termin gelöscht';

  @override
  String deleteRepeatingEventConfirm(String title) {
    return '„$title“ und alle Wiederholungen löschen? Einzelne Ausnahmen gibt es noch nicht, deshalb wird die ganze Serie gelöscht. Das lässt sich nicht rückgängig machen.';
  }

  @override
  String get eventEnds => 'Ende';

  @override
  String get eventEndDate => 'Enddatum';

  @override
  String get eventEndTime => 'Endzeit';

  @override
  String get eventEndError => 'Das Ende muss nach dem Beginn liegen.';

  @override
  String get repeat => 'Wiederholen';

  @override
  String get repeatNever => 'Nie';

  @override
  String get repeatDaily => 'Täglich';

  @override
  String get repeatWeekly => 'Wöchentlich';

  @override
  String get repeatEveryTwoWeeks => 'Alle 2 Wochen';

  @override
  String get repeatMonthly => 'Monatlich';

  @override
  String get repeatYearly => 'Jährlich';

  @override
  String get repeatUntil => 'Bis';

  @override
  String get repeatUntilDate => 'Enddatum der Serie';

  @override
  String get repeatUntilError => 'Das Enddatum liegt vor dem ersten Termin.';

  @override
  String get repeatSeriesNote => 'Änderungen gelten für die ganze Serie.';

  @override
  String repeatsUntil(String rule, String date) {
    return '$rule bis $date';
  }

  @override
  String get eventWhatsHappening => 'Was steht an?';

  @override
  String get addEvent => 'Termin hinzufügen';

  @override
  String get eventChipDate => 'Datum';

  @override
  String get eventChipTime => 'Zeit';

  @override
  String get eventChipMore => 'Mehr';

  @override
  String get eventMoreTitle => 'Mehr';

  @override
  String get eventPinned => 'Angeheftet';

  @override
  String get eventAudienceTogether => 'Zusammen';

  @override
  String get eventAudienceJustMe => 'Nur ich';

  @override
  String get eventPersonalYou => 'Nur du';

  @override
  String eventPersonalPartner(String name) {
    return 'Nur $name';
  }

  @override
  String get tomorrow => 'Morgen';

  @override
  String get thisWeekend => 'Dieses Wochenende';

  @override
  String get nextWeek => 'Nächste Woche';

  @override
  String get eventStarts => 'Beginn';

  @override
  String get eventLastDay => 'Letzter Tag';

  @override
  String get durationHalfHour => '30 Min.';

  @override
  String get durationOneHour => '1 Std.';

  @override
  String get durationTwoHours => '2 Std.';

  @override
  String get durationEvening => 'Ganzer Abend';

  @override
  String get durationNoEnd => 'Kein Ende';

  @override
  String get repeatEveryDay => 'Jeden Tag';

  @override
  String get repeatEveryWeek => 'Jede Woche';

  @override
  String get repeatEveryTwoWeeksPhrase => 'Alle 2 Wochen';

  @override
  String get repeatEveryMonth => 'Jeden Monat';

  @override
  String get repeatEveryYear => 'Jedes Jahr';

  @override
  String eventSummaryRepeat(String rule, String when) {
    return '$rule · ab $when';
  }

  @override
  String eventSummaryUntil(String summary, String date) {
    return '$summary · bis $date';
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
    return 'Wann: $summary. Tippen, um das Datum zu ändern.';
  }

  @override
  String reminderChipValue(String label) {
    return '$label vorher';
  }

  @override
  String get calendarWeek => 'Woche';

  @override
  String get calendarMonth => 'Monat';

  @override
  String get calendarToday => 'Heute';

  @override
  String get calendarNothingThisDay => 'An diesem Tag ist nichts geplant';

  @override
  String calendarDayLabel(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Termine',
      one: '1 Termin',
      zero: 'keine Termine',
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
      other: '$days Tage',
      one: '$days Tag',
      zero: 'Heute',
    );
    return 'ANGEHEFTET · $_temp0';
  }

  @override
  String get seeAll => 'Alle ansehen';

  @override
  String get homeActiveLists => 'Aktive Listen';

  @override
  String get homeUpcoming => 'Anstehend';

  @override
  String get homeRecentActivity => 'Letzte Aktivität';

  @override
  String homeSpentTogether(String month) {
    return 'Gemeinsam ausgegeben im $month';
  }

  @override
  String homeSpent(String month) {
    return 'Ausgegeben im $month';
  }

  @override
  String get homeInviteTitle => 'Gemacht für zwei';

  @override
  String get homeInviteBody =>
      'Lade deinen Partner ein und teile alles, was du hier angelegt hast.';

  @override
  String get homeInviteAction => 'Einladen';

  @override
  String get homeInviteDismiss => 'Schließen';

  @override
  String homeExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ausgaben',
      one: '1 Ausgabe',
    );
    return '$_temp0';
  }

  @override
  String activityAddedItem(String name, String item, String list) {
    return '$name hat $item zu $list hinzugefügt';
  }

  @override
  String activityAddedItems(String name, int count, String list) {
    return '$name hat $count Einträge zu $list hinzugefügt';
  }

  @override
  String activityCheckedItem(String name, String item, String list) {
    return '$name hat $item in $list abgehakt';
  }

  @override
  String activityCheckedItems(String name, int count, String list) {
    return '$name hat $count Einträge in $list abgehakt';
  }

  @override
  String checkedByCaption(String name) {
    return 'von $name';
  }

  @override
  String activityLoggedExpense(String name, String amount) {
    return '$name hat $amount erfasst';
  }

  @override
  String activityLoggedExpenseIn(String name, String amount, String category) {
    return '$name hat $amount erfasst · $category';
  }

  @override
  String activityAddedEvent(String name, String title, String date) {
    return '$name hat $title am $date hinzugefügt';
  }

  @override
  String partnerActive(String name, String ago) {
    return '$name war $ago aktiv';
  }

  @override
  String partnerJoined(String name) {
    return '$name ist beigetreten';
  }

  @override
  String get partnerJoinedGeneric => 'Dein Partner ist beigetreten';

  @override
  String partnerDeletedAccount(String name) {
    return '$name hat das Konto gelöscht. Deine Listen, Ausgaben und Termine sind weiterhin da.';
  }

  @override
  String get partnerDeletedAccountGeneric =>
      'Dein Partner hat das Konto gelöscht. Deine Listen, Ausgaben und Termine sind weiterhin da.';

  @override
  String get pinHintTitle => 'Termin anheften';

  @override
  String get pinHintBody =>
      'Hefte ein Datum im Kalender an, und es erscheint hier als Countdown.';

  @override
  String get openCalendar => 'Kalender öffnen';

  @override
  String get relativeJustNow => 'gerade eben';

  @override
  String relativeMinutesAgo(int count) {
    return 'vor $count Min.';
  }

  @override
  String relativeHoursAgo(int count) {
    return 'vor $count Std.';
  }

  @override
  String get relativeYesterday => 'gestern';

  @override
  String relativeDaysAgo(int count) {
    return 'vor $count Tagen';
  }

  @override
  String get splashOffline => 'Server nicht erreichbar. Neuer Versuch …';

  @override
  String get splashRetry => 'Erneut versuchen';

  @override
  String countdownDaysShort(int days) {
    return '$days T';
  }

  @override
  String get countdownTomorrow => 'Morgen';

  @override
  String get pinnedLabel => 'Angeheftet';

  @override
  String get syncDone => 'Synchronisiert';

  @override
  String get budget => 'Budget';

  @override
  String get budgetOptional => 'Budget (optional)';

  @override
  String get budgetNone => 'Kein Budget';

  @override
  String get budgetSet => 'Budget festlegen';

  @override
  String get budgetEdit => 'Budget bearbeiten';

  @override
  String get budgetRemove => 'Budget entfernen';

  @override
  String get budgetSpentSoFar => 'Bisher ausgegeben';

  @override
  String budgetOf(String spent, String budget) {
    return '$spent von $budget';
  }

  @override
  String budgetRemaining(String amount) {
    return 'noch $amount';
  }

  @override
  String budgetOverBy(String amount) {
    return '$amount über dem Budget';
  }

  @override
  String budgetSemantics(
    String budget,
    String spent,
    String planned,
    String status,
  ) {
    return 'Budget $budget. $spent ausgegeben, $planned geplant. $status';
  }

  @override
  String get delete => 'Löschen';

  @override
  String get doneAction => 'Fertig';

  @override
  String get swipeDeleteHint => 'Zum Löschen nach links wischen';

  @override
  String get deleteItemConfirmTitle => 'Diesen Eintrag löschen?';

  @override
  String get deleteItemConfirmBody => 'Er wird für euch beide entfernt.';

  @override
  String get deleteConfirmBodySolo => 'Das wird entfernt.';

  @override
  String get itemSaved => 'Gespeichert';

  @override
  String get itemTitleHint => 'Eintrag';

  @override
  String get itemNotesHint => 'Notizen hinzufügen';

  @override
  String get chipPrice => 'Preis';

  @override
  String get chipPriceRemove => 'Preis entfernen';

  @override
  String get chipAssignee => 'Zuständig';

  @override
  String get chipLink => 'Link';

  @override
  String get dueTomorrow => 'Morgen';

  @override
  String get dueThisWeekend => 'Dieses Wochenende';

  @override
  String get dueNextWeek => 'Nächste Woche';

  @override
  String get dueCalendar => 'Datum wählen';

  @override
  String get dueDateTitle => 'Fällig am';

  @override
  String get assigneeTitle => 'Zugewiesen an';

  @override
  String get linkTitle => 'Link';

  @override
  String get settingsLanguageSection => 'SPRACHE';

  @override
  String get settingsLanguageSystem => 'Gerätesprache';

  @override
  String get onboardingTitle => 'Richten wir euren Bereich ein';

  @override
  String get onboardingShoppingList => 'Einkaufsliste anlegen';

  @override
  String get onboardingExpense => 'Gemeinsame Ausgabe erfassen';

  @override
  String get onboardingExpenseSolo => 'Ausgabe erfassen';

  @override
  String get onboardingEvent => 'Einen Termin eintragen';

  @override
  String get onboardingSkip => 'Vorerst überspringen';

  @override
  String get onboardingShoppingListName => 'Einkauf';

  @override
  String settingsCurrencyChangeTitle(String code) {
    return 'Währung zu $code ändern?';
  }

  @override
  String settingsCurrencyChangeBody(String name) {
    return 'Ihr seht beide Beträge in $name. Bestehende Beträge werden nicht umgerechnet.';
  }

  @override
  String settingsCurrencyChangeBodySolo(String name) {
    return 'Beträge werden in $name angezeigt. Bestehende Beträge werden nicht umgerechnet.';
  }

  @override
  String get settingsCurrencyChangeConfirm => 'Ändern';

  @override
  String get settingsCurrencyOffline =>
      'Du bist offline. Verbinde dich mit dem Internet, um die Währung zu ändern.';

  @override
  String get oftenAdded => 'Oft hinzugefügt';

  @override
  String get startShopping => 'Einkauf starten';

  @override
  String shoppingProgress(int done, int total) {
    return '$done von $total';
  }

  @override
  String get shoppingInCart => 'Im Wagen';

  @override
  String get shoppingAllDone => 'Alles erledigt';

  @override
  String get shoppingAllDoneBody => 'Alles ist im Wagen.';

  @override
  String get shoppingFinish => 'Fertig';

  @override
  String get logAsExpense => 'Als Ausgabe erfassen';

  @override
  String listExpenseNote(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$name · $_temp0';
  }

  @override
  String get expenseLogged => 'Ausgabe erfasst';

  @override
  String get clearTickedItems => 'Abgehakte entfernen';

  @override
  String itemsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge entfernt',
      one: '1 Eintrag entfernt',
    );
    return '$_temp0';
  }

  @override
  String get shoppingEmpty => 'Nichts mehr zu kaufen';

  @override
  String get overviewEntryTitle => 'Ausgabenübersicht';

  @override
  String get overviewEntrySubtitle => 'Nach Kategorie und Zahler';

  @override
  String get overviewTitle => 'Ausgaben';

  @override
  String get overviewTotalCaption => 'GESAMT AUSGEGEBEN';

  @override
  String get overviewFirstMonth => 'Erster Monat';

  @override
  String overviewLess(String amount, String month) {
    return '$amount weniger als $month';
  }

  @override
  String overviewMore(String amount, String month) {
    return '$amount mehr als $month';
  }

  @override
  String overviewSame(String month) {
    return 'Wie $month';
  }

  @override
  String get overviewByCategory => 'Nach Kategorie';

  @override
  String get overviewUncategorized => 'Ohne Kategorie';

  @override
  String get overviewWhoPaid => 'Wer bezahlt hat';

  @override
  String overviewYouPaid(String amount) {
    return 'Du hast $amount bezahlt';
  }

  @override
  String overviewPartnerPaid(String name, String amount) {
    return '$name hat $amount bezahlt';
  }

  @override
  String overviewSharedPaid(String amount) {
    return 'Gemeinsam $amount';
  }

  @override
  String get overviewDaily => 'Tagesverlauf';

  @override
  String overviewEmptyTitle(String month) {
    return 'Keine Ausgaben im $month';
  }

  @override
  String get overviewEmptyBody =>
      'Füge eine Ausgabe hinzu, dann erscheint sie hier.';

  @override
  String get overviewPrevMonth => 'Vorheriger Monat';

  @override
  String get overviewNextMonth => 'Nächster Monat';

  @override
  String overviewCategorySemantics(String name, int percent) {
    return '$name $percent Prozent';
  }

  @override
  String overviewChartSemantics(String summary) {
    return 'Ausgaben nach Kategorie: $summary';
  }

  @override
  String overviewDailySemantics(int day) {
    return 'Tägliche Ausgaben, am höchsten an Tag $day';
  }

  @override
  String get shortcutAddToList => 'Zur Liste hinzufügen';

  @override
  String get shortcutLogExpense => 'Ausgabe erfassen';

  @override
  String get shortcutAddEvent => 'Termin hinzufügen';

  @override
  String get shortcutStartShopping => 'Einkauf starten';

  @override
  String deepLinkItemAdded(String item, String list) {
    return '$item zu $list hinzugefügt';
  }

  @override
  String get widgetWhenToday => 'Heute';

  @override
  String get widgetWhenTomorrow => 'Morgen';

  @override
  String widgetWhenInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count Tagen',
      one: 'In $count Tag',
    );
    return '$_temp0';
  }

  @override
  String get widgetNoUpcoming => 'Keine anstehenden Termine';

  @override
  String get widgetNoUpcomingHint => 'Plant etwas gemeinsam.';

  @override
  String get widgetNoUpcomingHintSolo =>
      'Füge einen Termin hinzu, um ihn hier zu sehen.';

  @override
  String get widgetNotPaired => 'Noch nicht verbunden';

  @override
  String get widgetNoLists => 'Noch keine Listen';

  @override
  String get widgetListDone => 'Nichts mehr zu besorgen';

  @override
  String widgetMore(int count) {
    return '+$count weitere';
  }

  @override
  String pushPrimerTitle(String name) {
    return 'Benachrichtigt werden, wenn $name etwas hinzufügt?';
  }

  @override
  String get pushPrimerTitleNoName =>
      'Benachrichtigt werden, wenn etwas Neues dazukommt?';

  @override
  String get pushPrimerBody =>
      'Wir sagen dir Bescheid zu gemeinsamen Listen, Ausgaben und Plänen. Du wählst, wozu, und kannst Ruhezeiten festlegen.';

  @override
  String get pushPrimerAccept => 'Aktivieren';

  @override
  String get pushPrimerDecline => 'Nicht jetzt';

  @override
  String get pushToastOpen => 'Öffnen';

  @override
  String get settingsNotificationsSection => 'BENACHRICHTIGUNGEN';

  @override
  String get notifEnabled => 'Benachrichtigungen';

  @override
  String get notifLists => 'Listenänderungen';

  @override
  String get notifExpenses => 'Ausgaben';

  @override
  String get notifCalendar => 'Kalender';

  @override
  String get notifQuietHours => 'Ruhezeiten';

  @override
  String get notifQuietFrom => 'Von';

  @override
  String get notifQuietTo => 'Bis';

  @override
  String get notifQuietHint =>
      'Zwischen diesen Zeiten gibt es keine Benachrichtigungen.';

  @override
  String get notifSystemOff =>
      'Benachrichtigungen sind für Oboje in den Einstellungen deines Handys ausgeschaltet. Du kannst sie dort jederzeit erlauben.';

  @override
  String get plusHeroSubtitle => 'für euch beide';

  @override
  String get plusHeroSubtitleSolo =>
      'für dich und deinen Partner, sobald ihr euch verbindet';

  @override
  String get plusBadge => 'Plus';

  @override
  String get plusBenefitsTitle => 'Das bekommt ihr';

  @override
  String get plusBenefitPhotos => 'Fotos bei Einträgen und Belegen';

  @override
  String get plusBenefitBudgets => 'Budgets für Listen und Kategorien';

  @override
  String get plusBenefitOverview => 'Ausgabenübersicht, Trends und CSV-Export';

  @override
  String get plusBenefitGoals => 'Mehr als ein Sparziel';

  @override
  String get plusBenefitWidgets => 'Widgets auf dem Home-Bildschirm';

  @override
  String get plusBenefitPhoneCalendars =>
      'Synchronisierung mit dem Handy-Kalender in beide Richtungen';

  @override
  String get plusBenefitAppIcons => 'Alternative App-Symbole';

  @override
  String get plusPlanYearly => 'Jährlich';

  @override
  String get plusPlanMonthly => 'Monatlich';

  @override
  String get plusSavePercent => '37 % sparen';

  @override
  String plusPricePerYear(String price) {
    return '$price/Jahr';
  }

  @override
  String plusPricePerMonth(String price) {
    return '$price/Monat';
  }

  @override
  String get plusPlaceholderYearlyPrice => '29,99 €';

  @override
  String get plusPlaceholderMonthlyPrice => '3,99 €';

  @override
  String get plusStartTrial => '7 Tage gratis testen';

  @override
  String get plusComingSoon => 'Bald verfügbar';

  @override
  String get plusRestore => 'Käufe wiederherstellen';

  @override
  String get plusSmallPrint =>
      'Das Abo verlängert sich automatisch, bis du es kündigst. Du kannst jederzeit in den Einstellungen von App Store oder Google Play kündigen.';

  @override
  String get plusTerms => 'Nutzungsbedingungen';

  @override
  String get plusPrivacy => 'Datenschutz';

  @override
  String get plusReassurance => 'Ein Abo gilt für beide Partner';

  @override
  String get plusReassuranceSolo =>
      'Sobald dein Partner beitritt, gilt Plus für euch beide';

  @override
  String get plusNoticeUnavailable => 'Käufe sind noch nicht verfügbar.';

  @override
  String get plusNoticeRestored => 'Käufe wiederhergestellt.';

  @override
  String get plusNoticeNothingToRestore => 'Nichts wiederherzustellen.';

  @override
  String get plusNoticeFailed =>
      'Etwas ist schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get plusSubscribe => 'Abonnieren';

  @override
  String get plusNoticeNetwork =>
      'Keine Verbindung. Prüfe dein Internet und versuche es erneut.';

  @override
  String get plusNoticeNotAllowed =>
      'Käufe sind auf diesem Gerät oder Konto nicht erlaubt.';

  @override
  String get plusNoticePending => 'Dein Kauf wartet auf Genehmigung.';

  @override
  String plusSettingsActiveUntil(String date) {
    return 'Aktiv bis $date';
  }

  @override
  String get plusSettingsFree => 'Kostenlos';

  @override
  String get plusGoalLockedHint => 'Ein zweites Sparziel gehört zu Oboje Plus';

  @override
  String get widgetLocked => 'Mit Oboje Plus freischalten';

  @override
  String get monthlyBudgetTitle => 'Budget diesen Monat';

  @override
  String get monthlyBudgetEmptyPrompt => 'Monatslimit festlegen';

  @override
  String get monthlyBudgetSheetTitle => 'Monatslimit';

  @override
  String get monthlyBudgetRemove => 'Limit entfernen';

  @override
  String monthlyBudgetOfLimit(String limit) {
    return 'von $limit';
  }

  @override
  String monthlyBudgetLeft(String amount) {
    return 'noch $amount';
  }

  @override
  String monthlyBudgetOver(String amount) {
    return '$amount drüber';
  }

  @override
  String monthlyBudgetDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage',
      one: 'Noch 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String monthlyBudgetPerDay(String amount) {
    return '≈ $amount pro Tag';
  }

  @override
  String monthlyBudgetLeftThisMonth(String amount) {
    return 'Diesen Monat noch $amount';
  }

  @override
  String monthlyBudgetLeftAfterThis(String amount) {
    return 'Danach noch $amount';
  }

  @override
  String monthlyBudgetOverTheLimit(String amount) {
    return '$amount über dem Limit';
  }

  @override
  String get monthlyBudgetOffline =>
      'Du bist offline. Verbinde dich mit dem Internet, um das Monatslimit zu ändern.';

  @override
  String monthlyBudgetSemantics(String spent, String limit, String status) {
    return 'Budget diesen Monat: $spent von $limit ausgegeben, $status';
  }

  @override
  String get settingsAboutSection => 'ÜBER OBOJE';

  @override
  String get whatsNewTitle => 'Was ist neu';

  @override
  String whatsNewSheetTitle(String version) {
    return 'Neu in $version';
  }

  @override
  String get whatsNewGotIt => 'Verstanden';

  @override
  String whatsNewVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get whatsNew110CalendarSyncTitle =>
      'Mit dem Handy-Kalender synchronisieren';

  @override
  String get whatsNew110CalendarSyncBody =>
      'Gemeinsame Termine landen im Kalender deiner Wahl, und Änderungen dort kommen zurück zu Oboje.';

  @override
  String get whatsNew110MoneyToolsTitle => 'Mehr aus eurem Geld machen';

  @override
  String get whatsNew110MoneyToolsBody =>
      'Budgets pro Kategorie mit Hinweis bei 80 % und 100 %, Trends über mehrere Monate und CSV-Export.';

  @override
  String get whatsNew110ReceiptArchiveTitle => 'Belegarchiv';

  @override
  String get whatsNew110ReceiptArchiveBody =>
      'Alle Belege an einem Ort, dazu Garantiedaten mit einer Erinnerung einen Monat vor Ablauf.';

  @override
  String get whatsNew110BudgetTitle => 'Monatliches Ausgabenlimit';

  @override
  String get whatsNew110BudgetBody =>
      'Leg unter Geld ein Monatslimit fest und sieh beim Eintragen gleich, was übrig bleibt.';

  @override
  String get whatsNew110ReceiptTitle => 'Belege scannen';

  @override
  String get whatsNew110ReceiptBody =>
      'Fotografier einen Beleg — Betrag und Datum werden ausgefüllt, das Foto bleibt bei der Ausgabe.';

  @override
  String get whatsNew110ScanListTitle => 'Einkaufsliste scannen';

  @override
  String get whatsNew110ScanListBody =>
      'Fotografier eine handgeschriebene Liste und die Punkte landen direkt auf deiner Liste.';

  @override
  String get whatsNew110CalendarWidgetsTitle => 'Kalender-Widgets';

  @override
  String get whatsNew110CalendarWidgetsBody =>
      'Euer nächster Termin im kleinen Widget, die kommende Woche im größeren.';

  @override
  String get whatsNew110WeeklyCheckInTitle => 'Wochen-Check-in';

  @override
  String get whatsNew110WeeklyCheckInBody =>
      'Jeden Sonntag ein kurzer Blick auf eure gemeinsame Woche.';

  @override
  String get whatsNew110MomentsTitle => 'Kleine Dankeschöns & Monatsrückblick';

  @override
  String get whatsNew110MomentsBody =>
      'Schick ein kurzes Dankeschön und sieh im Monatsrückblick, was ihr zusammen geschafft habt.';

  @override
  String get whatsNew110CalendarFixesTitle => 'Kalender-Korrekturen';

  @override
  String get whatsNew110CalendarFixesBody =>
      'Termine behalten genau das gewählte Datum und Countdowns stimmen.';

  @override
  String get widgetNothingPlanned => 'Nichts geplant';

  @override
  String get widgetAddDateHint => 'Termin hinzufügen';

  @override
  String get thanksAction => 'Danke';

  @override
  String get thanksDone => 'Bedankt';

  @override
  String activityThankedYou(String name, String what) {
    return '$name hat sich bei dir für $what bedankt';
  }

  @override
  String activityThankedYouPlain(String name) {
    return '$name hat sich bei dir bedankt';
  }

  @override
  String get notifThanks => 'Dankeschöns';

  @override
  String recapTitleTogether(String month) {
    return 'Euer $month zu zweit';
  }

  @override
  String recapTitleSolo(String month) {
    return 'Dein $month';
  }

  @override
  String get recapCardSubtitle => 'Seht, wie es lief';

  @override
  String get recapCardSubtitleSolo => 'Sieh, wie es lief';

  @override
  String get recapDismiss => 'Rückblick ausblenden';

  @override
  String get recapIntroBody => 'Das habt ihr beide geschafft.';

  @override
  String get recapIntroBodySolo => 'Ein Rückblick nur für dich.';

  @override
  String recapDatesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Termine im Kalender',
      one: 'Termin im Kalender',
    );
    return '$_temp0';
  }

  @override
  String recapTickedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Einträge abgehakt',
      one: 'Eintrag abgehakt',
    );
    return '$_temp0';
  }

  @override
  String recapListsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Listen erledigt',
      one: 'Liste erledigt',
    );
    return '$_temp0';
  }

  @override
  String get recapSpentTogether => 'zusammen ausgegeben';

  @override
  String get recapSpent => 'ausgegeben';

  @override
  String get recapWhereItWent => 'Wofür es ging';

  @override
  String recapChangeLess(int percent) {
    return '$percent % weniger als im Vormonat';
  }

  @override
  String recapChangeMore(int percent) {
    return '$percent % mehr als im Vormonat';
  }

  @override
  String get recapChangeSame => 'Ungefähr so viel wie im Vormonat';

  @override
  String recapGoalAt(String name, int percent) {
    return '$name steht bei $percent %';
  }

  @override
  String recapGoalSaved(String amount) {
    return '$amount im Monat gespart';
  }

  @override
  String recapGoalReached(String name) {
    return 'Ziel erreicht: $name';
  }

  @override
  String recapThanksLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dankeschöns ausgetauscht',
      one: 'Dankeschön ausgetauscht',
    );
    return '$_temp0';
  }

  @override
  String recapHighlightBusiestWeek(String range) {
    return 'Die ereignisreichste Woche war $range';
  }

  @override
  String recapHighlightTopList(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return 'Am meisten abgehakt: $name ($_temp0)';
  }

  @override
  String get recapYou => 'Du';

  @override
  String get recapDone => 'Fertig';

  @override
  String get goalCelebrationTitle => 'Ziel erreicht!';

  @override
  String goalCelebrationBody(String name) {
    return 'Ihr habt $name gemeinsam geschafft.';
  }

  @override
  String goalCelebrationBodySolo(String name) {
    return 'Du hast $name geschafft.';
  }

  @override
  String get goalCelebrationButton => 'Super';

  @override
  String get checkinCardTitle => 'Eure gemeinsame Woche';

  @override
  String get checkinCardTitleSolo => 'Deine Woche';

  @override
  String get checkinCardBody =>
      'Schau auf die Woche zurück und voraus auf die nächste. Das dauert zwei Minuten.';

  @override
  String get checkinCardAction => 'Starten';

  @override
  String get checkinSkip => 'Überspringen';

  @override
  String get checkinLoadError =>
      'Deine Woche konnte nicht zusammengestellt werden. Versuch es gleich noch einmal.';

  @override
  String get checkinSectionGoals => 'Sparziele';

  @override
  String get checkinWeekHeadline => 'So war eure gemeinsame Woche';

  @override
  String get checkinWeekHeadlineSolo => 'So war deine Woche';

  @override
  String checkinEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Termine',
      one: '1 Termin',
    );
    return '$_temp0 im Kalender';
  }

  @override
  String checkinMore(int count) {
    return '+$count weitere';
  }

  @override
  String checkinTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge abgehakt',
      one: '1 Eintrag abgehakt',
    );
    return '$_temp0';
  }

  @override
  String checkinTickedSplit(int me, int partner, String name) {
    return 'Du: $me · $name: $partner';
  }

  @override
  String checkinAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Einträge',
      one: '1 neuer Eintrag',
    );
    return '$_temp0 hinzugefügt';
  }

  @override
  String checkinMoneyHeadline(String amount) {
    return '$amount diese Woche ausgegeben';
  }

  @override
  String checkinMoneyExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ausgaben',
      one: '1 Ausgabe',
    );
    return 'bei $_temp0';
  }

  @override
  String checkinMoneyTop(String category, String amount) {
    return 'Größte Kategorie: $category ($amount)';
  }

  @override
  String checkinBudgetLeft(String amount, String month, String perDay) {
    return 'Noch $amount für den Rest im $month, ≈ $perDay pro Tag';
  }

  @override
  String checkinBudgetLeftOnly(String amount, String month) {
    return 'Noch $amount für den Rest im $month';
  }

  @override
  String checkinBudgetOver(String amount, String month) {
    return '$amount über dem Limit für $month';
  }

  @override
  String checkinBudgetUsedUp(String month) {
    return 'Das Limit für $month ist ausgeschöpft';
  }

  @override
  String get checkinGoalsHeadline => 'So stehen deine Sparziele';

  @override
  String checkinGoalDelta(String amount) {
    return '$amount diese Woche';
  }

  @override
  String checkinGoalProgress(int percent) {
    return '$percent % geschafft';
  }

  @override
  String get checkinGoalReached => 'Ziel erreicht';

  @override
  String get checkinGoalCrossed => 'Diese Woche erreicht';

  @override
  String get checkinAheadHeadline => 'Ein Blick auf die kommende Woche';

  @override
  String get checkinAheadEvents => 'Termine';

  @override
  String get checkinAheadPayments => 'Fällige Zahlungen';

  @override
  String get checkinAheadItems => 'Fällige Einträge';

  @override
  String get checkinQuietTitle => 'Eine ruhige Woche';

  @override
  String get checkinQuietBody =>
      'Nicht viel zu berichten, und das ist völlig in Ordnung. Genieß die Ruhe.';

  @override
  String get checkinDoneTitle => 'Alles im Blick';

  @override
  String get checkinDoneBody => 'Bis nächsten Sonntag.';

  @override
  String get checkinNotificationTitle => 'Eure gemeinsame Woche ist bereit';

  @override
  String get checkinNotificationTitleSolo => 'Deine Woche ist bereit';

  @override
  String get checkinNotificationBody =>
      'Nimm dir zwei Minuten für Rück- und Ausblick.';

  @override
  String get notifWeeklyCheckin => 'Wöchentlicher Check-in am Sonntag';

  @override
  String get plusBenefitScan => 'Belege und Listen scannen';

  @override
  String get plusBenefitReceipts => 'Belegarchiv und Garantie-Erinnerungen';

  @override
  String get scanReceiptAction => 'Beleg scannen';

  @override
  String get scanListAction => 'Liste scannen';

  @override
  String get scanReading => 'Wird gelesen …';

  @override
  String get scanReceiptFilledBoth =>
      'Betrag und Datum wurden aus dem Beleg übernommen. Bitte prüfe sie vor dem Speichern.';

  @override
  String get scanReceiptFilledAmount =>
      'Der Betrag wurde aus dem Beleg übernommen. Bitte prüfe ihn vor dem Speichern.';

  @override
  String get scanReceiptNoTotal =>
      'Auf dem Beleg konnten wir keine Gesamtsumme finden. Gib sie selbst ein; das Foto bleibt bei der Ausgabe.';

  @override
  String get scanListNoItems =>
      'Auf dem Foto haben wir keine Einträge gefunden. Versuche es mit einem schärferen Foto.';

  @override
  String get scanListReviewTitle => 'Gefundene Einträge';

  @override
  String get scanListReviewHint =>
      'Bearbeite oder wähle ab, was du nicht brauchst.';

  @override
  String scanListAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge hinzufügen',
      one: '1 Eintrag hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String get scanFeedbackQuestion => 'Hat der Scan gepasst?';

  @override
  String get scanFeedbackThanks => 'Danke für dein Feedback!';

  @override
  String get scanFeedbackGood => 'Ja, das stimmt';

  @override
  String get scanFeedbackBad => 'Nein, das stimmt nicht';

  @override
  String get scanFeedbackAddComment => 'Kommentar hinzufügen';

  @override
  String get scanFeedbackEditComment => 'Kommentar bearbeiten';

  @override
  String get scanFeedbackCommentTitle => 'Erzähl uns mehr';

  @override
  String get scanFeedbackCommentHint =>
      'Was hat gepasst, was nicht? Geschäft, Handschrift, Sprache…';

  @override
  String get scanFeedbackSend => 'Senden';

  @override
  String get receiptAttachFailed =>
      'Gespeichert, aber das Belegfoto konnte nicht angehängt werden.';

  @override
  String get receiptPhotoLoadFailed =>
      'Das Foto konnte nicht geladen werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get receiptsTitle => 'Belege';

  @override
  String get receiptsSearchHint => 'Belege durchsuchen';

  @override
  String get receiptsAllMonths => 'Alle Monate';

  @override
  String get receiptsMonthPickerTitle => 'Nach Monat filtern';

  @override
  String get receiptsEmptyTitle => 'Noch keine Belege';

  @override
  String get receiptsEmptyBody =>
      'Fotos, die du an Ausgaben anhängst oder beim Scannen eines Belegs aufnimmst, erscheinen hier.';

  @override
  String get receiptsFilteredEmptyTitle => 'Keine passenden Belege';

  @override
  String get receiptsFilteredEmptyBody =>
      'Setze deine Suche oder Filter zurück.';

  @override
  String get receiptsClearFilters => 'Filter zurücksetzen';

  @override
  String get receiptsOpenExpense => 'Ausgabe öffnen';

  @override
  String get warrantiesTitle => 'Garantien';

  @override
  String allWarrantiesRow(int count) {
    return 'Alle Garantien ($count)';
  }

  @override
  String get allWarrantiesTitle => 'Alle Garantien';

  @override
  String get warrantiesActiveSection => 'Aktiv';

  @override
  String get warrantiesExpiredSection => 'Abgelaufen';

  @override
  String get warrantyEndsToday => 'Endet heute';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage',
      one: 'Noch 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String warrantyMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Monate',
      one: 'Noch 1 Monat',
    );
    return '$_temp0';
  }

  @override
  String warrantyYearsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Jahre',
      one: 'Noch 1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String get warrantyExpired => 'Abgelaufen';

  @override
  String get warrantyChip => 'Garantie';

  @override
  String warrantyUntil(String date) {
    return 'Garantie bis $date';
  }

  @override
  String get warrantyPickerTitle => 'Garantie';

  @override
  String get warrantyPreset1Year => '1 Jahr';

  @override
  String get warrantyPreset2Years => '2 Jahre';

  @override
  String get warrantyPreset3Years => '3 Jahre';

  @override
  String get warrantyPickDate => 'Datum wählen';

  @override
  String get warrantyRemove => 'Garantie entfernen';

  @override
  String get warrantyNotificationTitle => 'Garantie läuft bald ab';

  @override
  String warrantyNotificationBody(String title, String date) {
    return 'Garantie für $title endet am $date';
  }

  @override
  String get categoryActionRename => 'Umbenennen';

  @override
  String get categoryActionSetBudget => 'Monatsbudget festlegen';

  @override
  String get categoryActionEditBudget => 'Monatsbudget bearbeiten';

  @override
  String get categoryActionDelete => 'Löschen';

  @override
  String categoryBudgetSheetTitle(String category) {
    return 'Budget für $category';
  }

  @override
  String get categoryBudgetRemove => 'Budget entfernen';

  @override
  String get categoryBudgetsTitle => 'Kategoriebudgets';

  @override
  String get categoryBudgetsSeeAll => 'Alle anzeigen';

  @override
  String categoryBudgetPreviewLeft(String category, String amount) {
    return '$category: $amount diesen Monat übrig';
  }

  @override
  String categoryBudgetPreviewLeftAfter(String category, String amount) {
    return '$category: danach $amount übrig';
  }

  @override
  String categoryBudgetPreviewOver(String category, String amount) {
    return '$category: $amount darüber';
  }

  @override
  String get categoryBudgetAlertTitle => 'Budget-Hinweis';

  @override
  String categoryBudgetAlert80(String category) {
    return '$category: 80 % des Monatsbudgets verbraucht';
  }

  @override
  String categoryBudgetAlert100(String category) {
    return '$category: 100 % des Monatsbudgets erreicht';
  }

  @override
  String get notifBudgetAlerts => 'Budget-Hinweise';

  @override
  String get trendsTitle => 'Trends';

  @override
  String get trendsRange6 => '6 Monate';

  @override
  String get trendsRange12 => '12 Monate';

  @override
  String get trendsAllCategories => 'Alle';

  @override
  String trendsMoreThanAverage(String amount, int months) {
    return '$amount mehr als euer $months-Monats-Schnitt';
  }

  @override
  String trendsLessThanAverage(String amount, int months) {
    return '$amount weniger als euer $months-Monats-Schnitt';
  }

  @override
  String trendsSameAsAverage(int months) {
    return 'Genau im $months-Monats-Schnitt';
  }

  @override
  String trendsAverageLabel(String amount) {
    return 'Ø $amount';
  }

  @override
  String trendsEmptyCaption(int months) {
    return 'Keine Ausgaben in den letzten $months Monaten';
  }

  @override
  String trendsBarSemantics(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get exportTransactionsAction => 'Transaktionen exportieren';

  @override
  String get exportRangeThisMonth => 'Dieser Monat';

  @override
  String get exportRangeLast3Months => 'Letzte 3 Monate';

  @override
  String get exportRangeThisYear => 'Dieses Jahr';

  @override
  String get exportRangeEverything => 'Alles';

  @override
  String get exportFailed =>
      'Exportdatei konnte nicht erstellt werden. Versuch es noch einmal.';

  @override
  String get csvColDate => 'Datum';

  @override
  String get csvColType => 'Typ';

  @override
  String get csvColCategory => 'Kategorie';

  @override
  String get csvColNote => 'Titel / Notiz';

  @override
  String get csvColAmount => 'Betrag';

  @override
  String get csvColCurrency => 'Währung';

  @override
  String get csvColPaidBy => 'Bezahlt von';

  @override
  String get csvColFund => 'Sparziel';

  @override
  String get csvColReceipt => 'Beleg';

  @override
  String get csvColWarrantyUntil => 'Garantie bis';

  @override
  String get csvTypeExpense => 'Ausgabe';

  @override
  String get csvTypeIncome => 'Einnahme';

  @override
  String get csvTypeFundDeposit => 'Einzahlung ins Sparziel';

  @override
  String get csvTypeFundWithdrawal => 'Entnahme aus Sparziel';

  @override
  String get csvYes => 'Ja';

  @override
  String get csvNo => 'Nein';

  @override
  String get trendsTooNewCaption => 'Dein Verlauf füllt sich mit jedem Monat';

  @override
  String get phoneExportNewCalendarNotGoogle =>
      'Erscheint nicht in Google Kalender. Wähle dafür unten einen Google-Kalender.';

  @override
  String phoneExportNotInGoogle(String name) {
    return 'Oboje-Termine landen in „$name“, den Google Kalender nicht anzeigt. Wähle einen Google-Kalender, um sie auch dort zu sehen.';
  }

  @override
  String get phoneExportMoveToGoogle => 'Google-Kalender verwenden';

  @override
  String get calendarSyncTooltip => 'Mit deinem Kalender synchronisieren';

  @override
  String get calendarSyncSheetTitle => 'Kalender-Sync';

  @override
  String get calendarSyncSheetHint =>
      'Zeig die Kalender deines Handys in Oboje und füge Oboje-Termine zu Google, iCloud oder einem anderen Kalender auf diesem Handy hinzu. Änderungen dort kommen zurück zu Oboje.';
}
