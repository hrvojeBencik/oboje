// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Oboje';

  @override
  String get tabHome => 'Home';

  @override
  String get tabLists => 'Liste';

  @override
  String get tabFinance => 'Soldi';

  @override
  String get tabCalendar => 'Calendario';

  @override
  String get emptyHomeTitle => 'È tutto pronto';

  @override
  String get emptyHomeBody =>
      'Aggiungi una lista, una spesa o una data con il pulsante +.';

  @override
  String get quickAddTitle => 'Aggiungi';

  @override
  String get quickAddExpense => 'Spesa';

  @override
  String get quickAddExpenseHint => 'Importo, categoria, chi ha pagato';

  @override
  String get quickAddListItem => 'Elemento di lista';

  @override
  String get quickAddListItemHint => 'In una qualsiasi delle tue liste';

  @override
  String get quickAddEvent => 'Evento';

  @override
  String get quickAddEventHint => 'Data, ora, fissa in evidenza (facoltativo)';

  @override
  String get emptyListsTitle => 'Ancora nessuna lista';

  @override
  String get emptyListsBody =>
      'Creane una e comparirà anche sul telefono del tuo partner.';

  @override
  String get emptyListsBodySolo => 'Creane una e inizia a spuntare le cose.';

  @override
  String get emptyListsAction => 'Nuova lista';

  @override
  String get listsTitle => 'Liste';

  @override
  String get newList => 'Nuova lista';

  @override
  String get listName => 'Nome della lista';

  @override
  String get listTypeLabel => 'Tipo';

  @override
  String get listTypeSimple => 'Semplice';

  @override
  String get listTypeSimpleHint => 'Lista rapida';

  @override
  String get listTypeComplex => 'Completa';

  @override
  String get listTypeComplexHint => 'Note, foto, costi, scadenze';

  @override
  String get templateStartFrom => 'Parti da un modello';

  @override
  String templateItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci',
      one: '1 voce',
    );
    return '$_temp0';
  }

  @override
  String get templateGroceries => 'Spesa settimanale';

  @override
  String get templateGroceriesItems =>
      'Latte|Pane|Uova|Frutta|Verdura|Caffè|Pasta|Formaggio|Carta igienica';

  @override
  String get templateTrip => 'Valigia per il viaggio';

  @override
  String get templateTripItems =>
      'Passaporti|Caricabatterie|Spazzolini|Medicine|Occhiali da sole|Costumi da bagno|Adattatore per la presa|Snack per il viaggio|Qualcosa da leggere';

  @override
  String get templateHosting => 'Cena con ospiti';

  @override
  String get templateHostingItems =>
      'Decidere il menù|Bevande|Stuzzichini|Ghiaccio|Sistemare il soggiorno|Sedie in più|Playlist|Candele';

  @override
  String get templateGifts => 'Idee regalo';

  @override
  String get templateGiftsItems =>
      'Un libro che amerebbe|Biglietti per un concerto o il teatro|Qualcosa di caldo da indossare|Una gita insieme|Qualcosa per la casa|Un biglietto scritto a mano';

  @override
  String get templateMoving => 'Trasloco';

  @override
  String get templateMovingItems =>
      'Prenotare il trasloco|Scatole e nastro adesivo|Etichettare ogni scatola|Cambiare indirizzo|Trasferire internet|Leggere i contatori|Pulire la vecchia casa|Restituire le chiavi';

  @override
  String get templateCleaning => 'Pulizie di primavera';

  @override
  String get templateCleaningItems =>
      'Finestre|Frigorifero|Forno|Armadi|Sotto i letti|Balcone|Tende|Piastrelle del bagno';

  @override
  String get create => 'Crea';

  @override
  String itemsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rimanenti',
      many: '$count rimanenti',
      one: '1 rimanente',
      zero: 'Tutto fatto',
    );
    return '$_temp0';
  }

  @override
  String itemsDone(int done, int total) {
    return '$done su $total completati';
  }

  @override
  String estimatedSuffix(String amount) {
    return '$amount stim.';
  }

  @override
  String get listDeleted => 'Lista eliminata';

  @override
  String get undo => 'Annulla';

  @override
  String get addItem => 'Aggiungi elemento';

  @override
  String get doneSection => 'Completati';

  @override
  String sharedWith(String name) {
    return 'condivisa con $name';
  }

  @override
  String get sharedWithPartner => 'condivisa con il tuo partner';

  @override
  String get renameList => 'Rinomina lista';

  @override
  String get deleteList => 'Elimina lista';

  @override
  String deleteListConfirm(String name) {
    return 'Eliminare “$name”? Non si può annullare.';
  }

  @override
  String get itemDeleted => 'Elemento eliminato';

  @override
  String get photos => 'Foto';

  @override
  String get addPhoto => 'Aggiungi foto';

  @override
  String get takePhoto => 'Scatta una foto';

  @override
  String get chooseFromLibrary => 'Scegli dalla libreria';

  @override
  String get removePhoto => 'Rimuovi foto';

  @override
  String dueLabel(String date) {
    return 'entro il $date';
  }

  @override
  String get emptyFinanceTitle => 'Nessuna spesa questo mese';

  @override
  String get emptyFinanceBody => 'Tocca + per aggiungerne una in tre secondi.';

  @override
  String get emptyFinanceAction => 'Aggiungi spesa';

  @override
  String get emptyCalendarTitle => 'Niente in programma';

  @override
  String get emptyCalendarBody =>
      'Aggiungi una data che dovete ricordare entrambi.';

  @override
  String get emptyCalendarBodySolo => 'Aggiungi una data che vuoi ricordare.';

  @override
  String get emptyCalendarAction => 'Nuovo evento';

  @override
  String get syncWaiting => 'In attesa di sincronizzazione';

  @override
  String get syncError =>
      'Alcune modifiche non sono state salvate. Continueremo a riprovare.';

  @override
  String get offlineBar =>
      'Offline · le modifiche verranno sincronizzate più tardi';

  @override
  String get welcomeTagline =>
      'Produttività per due. Liste, soldi e piani in un unico posto.';

  @override
  String get continueWithApple => 'Continua con Apple';

  @override
  String get continueWithGoogle => 'Continua con Google';

  @override
  String get continueWithEmail => 'Continua con l’email';

  @override
  String get termsCaptionLead => 'Continuando accetti i ';

  @override
  String get termsCaptionTerms => 'Termini';

  @override
  String get termsCaptionJoin => ' e l’';

  @override
  String get termsCaptionPrivacy => 'Informativa sulla privacy';

  @override
  String get termsCaptionEnd => '.';

  @override
  String get legalLinkFailed => 'Impossibile aprire la pagina. Riprova.';

  @override
  String get emailAuthTitle => 'Email';

  @override
  String get emailAuthSubtitle => 'Accedi o crea un account per voi due.';

  @override
  String get showPassword => 'Mostra password';

  @override
  String get hidePassword => 'Nascondi password';

  @override
  String get signIn => 'Accedi';

  @override
  String get signUp => 'Registrati';

  @override
  String get createAccount => 'Crea account';

  @override
  String get emailHint => 'Email';

  @override
  String get passwordHint => 'Password';

  @override
  String get forgotPassword => 'Password dimenticata?';

  @override
  String get resetEmailSent => 'Controlla la tua posta in arrivo.';

  @override
  String get invalidEmail => 'Inserisci un’email valida';

  @override
  String get passwordTooShort => 'La password deve avere almeno 8 caratteri';

  @override
  String get continueLabel => 'Continua';

  @override
  String get profileSetupTitle => 'Configura il tuo profilo';

  @override
  String get profileSetupNameHint => 'Il tuo nome';

  @override
  String get profilePhotoChange => 'Cambia foto';

  @override
  String get profilePhotoRemove => 'Rimuovi foto';

  @override
  String get profileNameRequired => 'Inserisci il tuo nome';

  @override
  String get genericError => 'Qualcosa è andato storto. Riprova.';

  @override
  String get pairingTitle => 'Invita il tuo partner';

  @override
  String get pairingInviteSubtitle =>
      'Condividi questo codice con il tuo partner. Quando lo inserisce, vedrete entrambi tutto quello che c’è qui. Vale 24 ore.';

  @override
  String pairingExpiresCaption(String date) {
    return 'Scade $date';
  }

  @override
  String get pairingNewCode => 'Scaduto. Ottieni un nuovo codice';

  @override
  String get pairingShareInvite => 'Condividi invito';

  @override
  String get pairingCopyCode => 'Copia codice';

  @override
  String pairingInviteMessage(String appName, String code) {
    return 'Unisciti a me su $appName! Scarica l’app qui: https://oboje.app/get\nPoi scegli “Ho un codice” e inserisci $code.';
  }

  @override
  String get pairingCodeCopied => 'Codice copiato';

  @override
  String get pairingHaveCode => 'Ho un codice';

  @override
  String get pairingShowMyCode => 'Mostra il mio codice';

  @override
  String get pairingContinueSolo => 'Continua senza partner';

  @override
  String get pairingCurrencyPickerTitle => 'Scegli la valuta';

  @override
  String get currencyPickerSearchHint => 'Cerca per codice, nome o simbolo';

  @override
  String get currencyPickerCommon => 'Più comuni';

  @override
  String get currencyPickerAll => 'Tutte le valute';

  @override
  String get currencyPickerNoResults => 'Nessuna valuta trovata';

  @override
  String get pairingEnterSubtitle =>
      'Inserisci il codice di 6 caratteri che ti ha condiviso il tuo partner.';

  @override
  String get pairingConnect => 'Collega';

  @override
  String get pairingInvalidCode => 'Questo codice non è valido';

  @override
  String get pairingExpired => 'Questo codice è scaduto';

  @override
  String get pairingOwnCode => 'Questo è il tuo codice';

  @override
  String get pairingAlreadyPaired => 'Hai già un collegamento attivo';

  @override
  String get pairingCurrencyMismatch =>
      'Il tuo spazio e quello del tuo partner usano valute diverse, quindi i tuoi soldi non possono passare. Puoi ricominciare da zero.';

  @override
  String get pairingSyncIncomplete =>
      'Non è stato possibile inviare le tue modifiche. Controlla la connessione e riprova.';

  @override
  String get pairingUnknownError => 'Qualcosa è andato storto. Riprova.';

  @override
  String get guestStart => 'Inizia senza account';

  @override
  String get guestOrSignIn => 'o accedi';

  @override
  String get guestAccountTitle => 'Crea il tuo account';

  @override
  String get guestAccountBodyInvite =>
      'Per invitare qualcuno ti serve un account. Le tue liste, i soldi e le date vengono con te.';

  @override
  String get guestAccountBodyPlus =>
      'Per Oboje Plus ti serve un account. Le tue liste, i soldi e le date vengono con te.';

  @override
  String get guestAccountBodySettings =>
      'Le tue liste, i soldi e le date vengono con te e restano al sicuro se perdi questo telefono.';

  @override
  String get guestDataTitle =>
      'Aggiungere quello che hai inserito su questo telefono?';

  @override
  String get guestDataBody =>
      'Questo account ha già uno spazio. Possiamo aggiungerci le tue liste, i soldi e le date. Lo vedranno tutte le persone nello spazio.';

  @override
  String guestDataMoneyStays(String currency) {
    return 'Le tue spese e le tue entrate non si possono aggiungere, perché quello spazio usa $currency. Verranno eliminate.';
  }

  @override
  String get guestDataBring => 'Aggiungilo';

  @override
  String get guestDataLeave => 'Eliminalo';

  @override
  String get guestDataLeaveConfirmBody =>
      'Quello che hai inserito su questo telefono prima di accedere verrà eliminato. Non si può annullare.';

  @override
  String get settingsGuestTitle => 'Ancora nessun account';

  @override
  String get settingsGuestHint =>
      'È tutto solo su questo telefono. Crea un account per tenerlo al sicuro e condividerlo.';

  @override
  String get settingsGuestAccount => 'Crea un account o accedi';

  @override
  String get settingsGuestErase => 'Elimina tutto da questo telefono';

  @override
  String get settingsGuestEraseTitle => 'Eliminare tutto?';

  @override
  String get settingsGuestEraseBody =>
      'Le tue liste, i soldi e le date verranno eliminati da questo telefono. Non ne esiste una copia altrove.';

  @override
  String get settingsGuestEraseConfirm => 'Elimina';

  @override
  String get bringDataTitle =>
      'Portare le tue liste, i soldi e le date nello spazio condiviso?';

  @override
  String get bringDataBody =>
      'Tutto ciò che hai aggiunto nel tuo spazio passa in quello condiviso e lo vedete entrambi. Oppure ricomincia da zero: le tue liste, i tuoi soldi e le tue date vengono messi da parte e tornano se mai vi scollegherete.';

  @override
  String get bringDataBring => 'Portalo';

  @override
  String get bringDataFresh => 'Ricomincia da zero';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsProfileSection => 'PROFILO';

  @override
  String get settingsPartnerSection => 'PARTNER';

  @override
  String get settingsInvitePartner => 'Invita il tuo partner';

  @override
  String get settingsInvitePartnerHint =>
      'Condividi un codice per pianificare insieme';

  @override
  String get settingsPartnershipSection => 'COLLEGAMENTO';

  @override
  String get settingsSpaceSection => 'IL TUO SPAZIO';

  @override
  String get settingsAccountSection => 'ACCOUNT';

  @override
  String get settingsAppearanceSection => 'ASPETTO';

  @override
  String get settingsLegalSection => 'LEGALE';

  @override
  String get settingsTerms => 'Termini d’uso';

  @override
  String get settingsPrivacy => 'Informativa sulla privacy';

  @override
  String get settingsAnalytics => 'Condividi dati d’uso anonimi';

  @override
  String get settingsAnalyticsHint =>
      'Ci aiuta a capire quali funzioni vengono usate. Niente pubblicità, niente di ciò che scrivi, nessun ID del dispositivo.';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Chiaro';

  @override
  String get settingsThemeDark => 'Scuro';

  @override
  String get settingsHaptics => 'Feedback aptico';

  @override
  String get settingsPhoneCalendars => 'Calendari del telefono';

  @override
  String get settingsPhoneCalendarsHint =>
      'Mostra gli eventi dei calendari del tuo telefono accanto a quelli condivisi. Restano su questo telefono e non vengono mai condivisi.';

  @override
  String get settingsPhoneCalendarsDenied =>
      'Oboje non può vedere i tuoi calendari. Puoi consentirlo nelle impostazioni del telefono quando vuoi.';

  @override
  String get settingsPhoneCalendarsOpenSettings => 'Apri impostazioni';

  @override
  String get settingsPhoneCalendarsPick => 'Calendari da mostrare';

  @override
  String get settingsPhoneCalendarsNone =>
      'Nessun calendario trovato su questo telefono.';

  @override
  String get phoneExport => 'Aggiungi gli eventi di Oboje al mio calendario';

  @override
  String get phoneExportHint =>
      'I tuoi eventi compaiono nel calendario del telefono e restano sincronizzati in entrambe le direzioni.';

  @override
  String get phoneExportExplainerTitle =>
      'I tuoi eventi Oboje, nel tuo calendario';

  @override
  String get phoneExportExplainerShared =>
      'Oboje aggiunge i vostri eventi condivisi, e i tuoi «Solo io», a un calendario di questo telefono. Gli eventi «Solo io» del tuo partner restano privati.';

  @override
  String get phoneExportExplainerBothWays =>
      'Cambia lì il titolo, l’orario o il luogo e Oboje lo aggiorna per entrambi. Se ne elimini uno lì, viene eliminato anche in Oboje, con un attimo per annullare.';

  @override
  String get phoneExportExplainerOff =>
      'Disattivalo quando vuoi e Oboje toglie i suoi eventi dal tuo calendario.';

  @override
  String get phoneExportContinue => 'Continua';

  @override
  String get phoneExportPickTitle => 'Scegli un calendario';

  @override
  String get phoneExportNewCalendar => 'Nuovo calendario «Oboje»';

  @override
  String get phoneExportNewCalendarHint => 'Tiene insieme gli eventi di Oboje';

  @override
  String get phoneExportNewCalendarLocal => 'Solo su questo telefono';

  @override
  String get phoneExportUseCalendar => 'Usa questo calendario';

  @override
  String get phoneExportCreateFailed =>
      'Questo telefono non è riuscito a creare un nuovo calendario. Scegline uno dei tuoi.';

  @override
  String get phoneExportUnavailable =>
      'Quel calendario non accetta nuovi eventi. Scegline un altro.';

  @override
  String get phoneExportAccountLocal => 'Su questo telefono';

  @override
  String get phoneExportAccountOther => 'Altri';

  @override
  String phoneExportStatus(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventi',
      one: '1 evento',
    );
    return 'Calendario: $name · $_temp0';
  }

  @override
  String phoneExportSynced(String time) {
    return 'sincronizzato $time';
  }

  @override
  String get phoneExportSyncing => 'Sincronizzazione…';

  @override
  String get phoneExportSyncNow => 'Sincronizza ora';

  @override
  String get phoneExportChangeHint => 'Scegli un altro calendario';

  @override
  String get phoneExportPausedMassDelete =>
      'In pausa: molti eventi di Oboje sono spariti dal tuo calendario tutti insieme. In Oboje non è stato eliminato nulla.';

  @override
  String get phoneExportPausedCalendarMissing =>
      'In pausa: il calendario usato da Oboje non c’è più. Scegline un altro per continuare.';

  @override
  String get phoneExportPausedPermission =>
      'In pausa: Oboje non riesce più ad accedere al tuo calendario.';

  @override
  String get phoneExportResume => 'Aggiungili di nuovo';

  @override
  String get phoneExportChooseCalendar => 'Scegli un calendario';

  @override
  String get phoneExportAllowAccess => 'Consenti accesso';

  @override
  String get phoneExportPlusLapsed =>
      'In attesa di Plus. I tuoi eventi restano nel calendario così come sono.';

  @override
  String get phoneExportNeedsAccess =>
      'Oboje ha bisogno dell’accesso completo ai tuoi calendari per aggiungere eventi. Puoi consentirlo nelle impostazioni del telefono.';

  @override
  String get phoneExportRemoved =>
      'Gli eventi di Oboje sono stati tolti dal tuo calendario.';

  @override
  String phoneExportDeletedInPhone(String title) {
    return '«$title» è stato eliminato nel calendario del telefono';
  }

  @override
  String get phoneExportBannerTitle =>
      'Sincronizzazione del calendario in pausa';

  @override
  String get phoneExportBannerReview => 'Controlla';

  @override
  String get fromYourPhone => 'Dal tuo telefono';

  @override
  String get deviceEventOpen => 'Apri in Calendario';

  @override
  String get deviceEventNoTitle => '(Senza titolo)';

  @override
  String get deviceEventReadOnlyNote =>
      'Lo vedi solo tu. Modificalo nell’app Calendario.';

  @override
  String get settingsDisconnect => 'Scollega';

  @override
  String settingsDisconnectConfirmTitle(String name) {
    return 'Scollegarti da $name?';
  }

  @override
  String get settingsDisconnectConfirmBody =>
      'Le vostre liste, spese ed eventi condivisi restano indietro e non verranno più mostrati a nessuno di voi. Ognuno tornerà nel proprio spazio.';

  @override
  String get settingsCancel => 'Annulla';

  @override
  String settingsConnectedSince(String date) {
    return 'Collegamento attivo dal $date';
  }

  @override
  String get settingsCurrencyLabel => 'Valuta';

  @override
  String get settingsSignOut => 'Esci';

  @override
  String get settingsSignOutUnsyncedTitle =>
      'Uscire con modifiche non sincronizzate?';

  @override
  String settingsSignOutUnsyncedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count modifiche non sono state sincronizzate e andranno perse se esci.',
      many:
          '$count modifiche non sono state sincronizzate e andranno perse se esci.',
      one: '1 modifica non è stata sincronizzata e andrà persa se esci.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSignOutAnyway => 'Esci comunque';

  @override
  String get settingsDeleteAccount => 'Elimina account';

  @override
  String get settingsDeleteAccountTitle => 'Eliminare il tuo account?';

  @override
  String settingsDeleteAccountBody(String appName) {
    return 'Questo elimina definitivamente il tuo account $appName e il tuo profilo, e ti disconnette da ogni dispositivo. Non si può annullare.\n\nIl tuo partner tiene lo spazio che condividevate, con tutte le vostre liste, i soldi e le date, come suo. Ciò che era solo tuo viene cancellato.\n\nLe modifiche non ancora sincronizzate potrebbero andare perse.';
  }

  @override
  String settingsDeleteAccountBodySolo(String appName) {
    return 'Questo elimina definitivamente il tuo account $appName e il tuo profilo, e ti disconnette da ogni dispositivo. Non si può annullare.\n\nLe tue liste, spese, eventi e allegati vengono eliminati entro 30 giorni.\n\nLe modifiche non ancora sincronizzate potrebbero andare perse.';
  }

  @override
  String settingsDeleteAccountTypeHint(String phrase) {
    return 'Scrivi $phrase per confermare';
  }

  @override
  String get settingsDeleteAccountPhrase => 'ELIMINA';

  @override
  String get settingsDeleteAccountConfirm => 'Elimina il mio account';

  @override
  String get settingsDeleteAccountOffline =>
      'Sei offline. Connettiti a internet per eliminare il tuo account. Non è stato eliminato nulla.';

  @override
  String get settingsDeleteAccountFailed =>
      'Non siamo riusciti a eliminare il tuo account. Non è stato eliminato nulla. Riprova.';

  @override
  String settingsVersion(String version) {
    return 'Oboje $version';
  }

  @override
  String get description => 'Descrizione';

  @override
  String get descriptionHint => 'Aggiungi note, taglia, colore…';

  @override
  String get link => 'Link';

  @override
  String get linkHint => 'Incolla un link';

  @override
  String get copied => 'Copiato';

  @override
  String get dueDate => 'Scadenza';

  @override
  String get noDueDate => 'Nessuna scadenza';

  @override
  String get estimatedCost => 'Costo stimato';

  @override
  String get assignedTo => 'Assegnato a';

  @override
  String get assigneeMe => 'Tu';

  @override
  String get assigneePartner => 'Partner';

  @override
  String get formerPartner => 'Ex partner';

  @override
  String get assigneeNobody => 'Nessuno';

  @override
  String get markPurchased => 'Segna come acquistato';

  @override
  String get purchased => 'Acquistato';

  @override
  String get undoPurchase => 'Annulla';

  @override
  String get purchasedSnack => 'Aggiunto ai tuoi acquisti';

  @override
  String get addExpense => 'Aggiungi spesa';

  @override
  String get save => 'Salva';

  @override
  String get quickAddItemTitle => 'Aggiungi elemento';

  @override
  String get add => 'Aggiungi';

  @override
  String get comingSoon => 'In arrivo';

  @override
  String get createListFirst => 'Crea prima una lista';

  @override
  String itemAddedTo(String list) {
    return 'Aggiunto a $list';
  }

  @override
  String get addTransactionTitle => 'Aggiungi movimento';

  @override
  String get addIncome => 'Aggiungi entrata';

  @override
  String get addToFund => 'Aggiungi al fondo';

  @override
  String get withdrawFromFund => 'Preleva';

  @override
  String get saveChanges => 'Salva modifiche';

  @override
  String get closeLabel => 'Chiudi';

  @override
  String get deleteTransactionAction => 'Elimina movimento';

  @override
  String get deleteTransactionConfirmTitle => 'Eliminare questo movimento?';

  @override
  String get deleteTransactionConfirmBody => 'Verrà rimosso per entrambi.';

  @override
  String get discardExpenseTitle => 'Scartare questa spesa?';

  @override
  String get discardEntryTitle => 'Scartare questa voce?';

  @override
  String get discardEventTitle => 'Scartare questo evento?';

  @override
  String get discardEntryBody => 'Quello che hai inserito andrà perso.';

  @override
  String get discardAction => 'Scarta';

  @override
  String get keepEditingAction => 'Continua a modificare';

  @override
  String get numpadDecimal => 'Separatore decimale';

  @override
  String get titleFieldHint => 'Per cosa?';

  @override
  String chipPaidBy(String name) {
    return 'Ha pagato $name';
  }

  @override
  String get chipPaidByYou => 'Pagato da te';

  @override
  String get paidByYou => 'pagato da te';

  @override
  String get chipDateYesterday => 'Ieri';

  @override
  String get chipDatePick => 'Scegli una data';

  @override
  String get chipDone => 'Fatto';

  @override
  String get chipPaidByTitle => 'Pagato da';

  @override
  String get chipDateTitle => 'Data';

  @override
  String get chipCategoryTitle => 'Categoria';

  @override
  String get chipFundTitle => 'Fondo';

  @override
  String amountSemanticsEmpty(String currency) {
    return 'Importo, zero $currency';
  }

  @override
  String amountSemanticsWhole(int whole, String currency) {
    return 'Importo, $whole $currency';
  }

  @override
  String amountSemanticsFraction(
    int whole,
    String currency,
    int fraction,
    String unit,
  ) {
    return 'Importo, $whole $currency e $fraction $unit';
  }

  @override
  String get fractionUnitCents => 'centesimi';

  @override
  String get fractionUnitThousandths => 'millesimi';

  @override
  String get typeExpense => 'Spesa';

  @override
  String get typeIncome => 'Entrata';

  @override
  String get typeFund => 'Fondo';

  @override
  String get payerMe => 'Tu';

  @override
  String get payerShared => 'Condivisa';

  @override
  String get today => 'Oggi';

  @override
  String get note => 'Nota';

  @override
  String get noteHint => 'Aggiungi una nota';

  @override
  String get receipt => 'Ricevuta';

  @override
  String get addReceipt => 'Aggiungi ricevuta';

  @override
  String get hasReceipt => 'Con ricevuta';

  @override
  String get chooseCategory => 'Scegli una categoria';

  @override
  String get chooseFund => 'Scegli un fondo';

  @override
  String get transactionSaved => 'Movimento salvato';

  @override
  String get editTransactionTitle => 'Modifica movimento';

  @override
  String get transactionDeleted => 'Movimento eliminato';

  @override
  String get financeTitle => 'Soldi';

  @override
  String monthSpend(String month) {
    return 'SPESE DI $month';
  }

  @override
  String get segmentTransactions => 'Movimenti';

  @override
  String get segmentFunds => 'Fondi';

  @override
  String get filterAll => 'Tutti';

  @override
  String get todayLabel => 'OGGI';

  @override
  String get yesterdayLabel => 'IERI';

  @override
  String paidBy(String name) {
    return 'pagato da $name';
  }

  @override
  String get newFund => 'Nuovo fondo';

  @override
  String get editFund => 'Modifica fondo';

  @override
  String get deleteFund => 'Elimina fondo';

  @override
  String get fundNotEmpty =>
      'Preleva tutto il saldo fino a zero prima di eliminare questo fondo.';

  @override
  String get fundInUse => 'Questo fondo è usato da una regola ricorrente';

  @override
  String get insufficientFunds => 'Non c’è abbastanza in questo fondo.';

  @override
  String availableBalance(String amount) {
    return 'Disponibile: $amount';
  }

  @override
  String get fundName => 'Nome del fondo';

  @override
  String get fundTarget => 'Importo obiettivo';

  @override
  String get fundDeadlineLabel => 'Scadenza';

  @override
  String get fundGoalTitle => 'Obiettivo';

  @override
  String get fundGoalOptional => 'Facoltativo';

  @override
  String get fundIconTitle => 'Icona';

  @override
  String get fundByTitle => 'Entro';

  @override
  String get fundClear => 'Cancella';

  @override
  String fundSaveMonthly(String amount, String month) {
    return 'Metti da parte $amount al mese per arrivarci entro $month';
  }

  @override
  String get fundDatePassed => 'La data obiettivo è passata';

  @override
  String fundDeadline(String date) {
    return 'entro $date';
  }

  @override
  String fundOf(String current, String target) {
    return '$current su $target';
  }

  @override
  String get goalReached => 'Obiettivo raggiunto';

  @override
  String toGo(String amount) {
    return 'Mancano $amount';
  }

  @override
  String get fundBalanceLabel => 'SALDO';

  @override
  String get deposit => 'Versa';

  @override
  String get withdraw => 'Preleva';

  @override
  String get history => 'Cronologia';

  @override
  String get emptyFundsTitle => 'Ancora nessun fondo';

  @override
  String get emptyFundsBody =>
      'Creane uno per iniziare a risparmiare insieme per qualcosa.';

  @override
  String get emptyFundsBodySolo =>
      'Creane uno per iniziare a risparmiare per qualcosa.';

  @override
  String get recurringTitle => 'Ricorrenti';

  @override
  String get newRecurring => 'Nuova ricorrenza';

  @override
  String get editRecurring => 'Modifica ricorrenza';

  @override
  String get frequencyWeekly => 'Settimanale';

  @override
  String get frequencyMonthly => 'Mensile';

  @override
  String get frequencyYearly => 'Annuale';

  @override
  String nextRun(String date) {
    return 'prossima $date';
  }

  @override
  String get firstRun => 'Prima volta';

  @override
  String get ruleDeleted => 'Regola eliminata';

  @override
  String get emptyRecurringTitle => 'Ancora nessuna regola ricorrente';

  @override
  String get emptyRecurringBody =>
      'Creane una per le bollette e i trasferimenti che si ripetono ogni settimana, mese o anno.';

  @override
  String get recurringSubscription => 'Abbonamento';

  @override
  String get recurringSubscriptionHint => 'Streaming, app, iscrizioni';

  @override
  String get recurringSectionSubscriptions => 'Abbonamenti';

  @override
  String get recurringSectionBills => 'Bollette';

  @override
  String get recurringSectionIncome => 'Entrate e risparmi';

  @override
  String get recurringEveryMonth => 'Esce ogni mese';

  @override
  String recurringPerMonth(String amount) {
    return '$amount al mese';
  }

  @override
  String recurringPerYear(String amount) {
    return '$amount all’anno';
  }

  @override
  String recurringSubscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abbonamenti',
      one: '1 abbonamento',
    );
    return '$_temp0';
  }

  @override
  String get recurringDueToday => 'oggi';

  @override
  String get recurringDueTomorrow => 'domani';

  @override
  String recurringDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tra $count giorni',
      one: 'tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get recurringPaused => 'In pausa';

  @override
  String recurringEntryActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attive',
      one: '1 attiva',
    );
    return '$_temp0';
  }

  @override
  String get recurringEntryEmpty => 'Aggiungi affitto, abbonamenti…';

  @override
  String get categoriesTitle => 'Categorie';

  @override
  String get categoryName => 'Nome della categoria';

  @override
  String get newCategory => 'Nuova categoria';

  @override
  String get renameCategory => 'Rinomina categoria';

  @override
  String get categoryInUse =>
      'Questa categoria è usata da un movimento e non può essere eliminata.';

  @override
  String get categoryDeleted => 'Categoria eliminata';

  @override
  String get kindExpense => 'Spesa';

  @override
  String get kindIncome => 'Entrata';

  @override
  String get cancel => 'Annulla';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get todayGroup => 'OGGI';

  @override
  String get thisWeekGroup => 'QUESTA SETTIMANA';

  @override
  String get laterGroup => 'PIÙ AVANTI';

  @override
  String get earlier => 'Precedenti';

  @override
  String get allDay => 'Tutto il giorno';

  @override
  String get newEvent => 'Nuovo evento';

  @override
  String get editEvent => 'Modifica evento';

  @override
  String get eventTitleHint => 'Titolo dell’evento';

  @override
  String get location => 'Luogo';

  @override
  String get locationHint => 'Luogo';

  @override
  String get reminder => 'Promemoria';

  @override
  String get reminderNone => 'Nessuno';

  @override
  String get reminder15m => '15 min';

  @override
  String get reminder1h => '1 ora';

  @override
  String get reminder1d => '1 giorno';

  @override
  String get reminder1w => '1 settimana';

  @override
  String get noReminder => 'Nessun promemoria';

  @override
  String remindBefore(String label) {
    return 'Ricorda $label prima';
  }

  @override
  String reminderBody(String label, String time) {
    return 'tra $label · $time';
  }

  @override
  String get pinCountdown => 'Fissa il conto alla rovescia in Home';

  @override
  String get showCountdownOnHome => 'Mostra il conto alla rovescia in Home';

  @override
  String get deleteEvent => 'Elimina evento';

  @override
  String deleteEventConfirm(String title) {
    return 'Eliminare “$title”? Non si può annullare.';
  }

  @override
  String get eventDeleted => 'Evento eliminato';

  @override
  String deleteRepeatingEventConfirm(String title) {
    return 'Eliminare “$title” e tutte le sue ripetizioni? Non ci sono ancora eccezioni per singole date, quindi viene eliminata l’intera serie. Non si può annullare.';
  }

  @override
  String get eventEnds => 'Fine';

  @override
  String get eventEndDate => 'Data di fine';

  @override
  String get eventEndTime => 'Ora di fine';

  @override
  String get eventEndError => 'La fine deve essere successiva all’inizio.';

  @override
  String get repeat => 'Ripeti';

  @override
  String get repeatNever => 'Mai';

  @override
  String get repeatDaily => 'Ogni giorno';

  @override
  String get repeatWeekly => 'Ogni settimana';

  @override
  String get repeatEveryTwoWeeks => 'Ogni 2 settimane';

  @override
  String get repeatMonthly => 'Ogni mese';

  @override
  String get repeatYearly => 'Ogni anno';

  @override
  String get repeatUntil => 'Fino a';

  @override
  String get repeatUntilDate => 'Data limite';

  @override
  String get repeatUntilError =>
      'La data limite è precedente alla prima occorrenza.';

  @override
  String get repeatSeriesNote => 'Le modifiche si applicano a tutta la serie.';

  @override
  String repeatsUntil(String rule, String date) {
    return '$rule fino al $date';
  }

  @override
  String get eventWhatsHappening => 'Cosa succede?';

  @override
  String get addEvent => 'Aggiungi evento';

  @override
  String get eventChipDate => 'Data';

  @override
  String get eventChipTime => 'Ora';

  @override
  String get eventChipMore => 'Altro';

  @override
  String get eventMoreTitle => 'Altro';

  @override
  String get eventPinned => 'Fissato';

  @override
  String get eventAudienceTogether => 'Insieme';

  @override
  String get eventAudienceJustMe => 'Solo io';

  @override
  String get eventPersonalYou => 'Solo tu';

  @override
  String eventPersonalPartner(String name) {
    return 'Solo $name';
  }

  @override
  String get tomorrow => 'Domani';

  @override
  String get thisWeekend => 'Questo weekend';

  @override
  String get nextWeek => 'Prossima settimana';

  @override
  String get eventStarts => 'Inizio';

  @override
  String get eventLastDay => 'Ultimo giorno';

  @override
  String get durationHalfHour => '30 min';

  @override
  String get durationOneHour => '1 ora';

  @override
  String get durationTwoHours => '2 ore';

  @override
  String get durationEvening => 'Tutta la sera';

  @override
  String get durationNoEnd => 'Senza fine';

  @override
  String get repeatEveryDay => 'Ogni giorno';

  @override
  String get repeatEveryWeek => 'Ogni settimana';

  @override
  String get repeatEveryTwoWeeksPhrase => 'Ogni 2 settimane';

  @override
  String get repeatEveryMonth => 'Ogni mese';

  @override
  String get repeatEveryYear => 'Ogni anno';

  @override
  String eventSummaryRepeat(String rule, String when) {
    return '$rule · da $when';
  }

  @override
  String eventSummaryUntil(String summary, String date) {
    return '$summary · fino al $date';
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
    return 'Quando: $summary. Tocca per cambiare la data.';
  }

  @override
  String reminderChipValue(String label) {
    return '$label prima';
  }

  @override
  String get calendarWeek => 'Settimana';

  @override
  String get calendarMonth => 'Mese';

  @override
  String get calendarToday => 'Oggi';

  @override
  String get calendarNothingThisDay => 'Niente in programma per questo giorno';

  @override
  String calendarDayLabel(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventi',
      many: '$count eventi',
      one: '1 evento',
      zero: 'nessun evento',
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
      other: '$days giorni',
      many: '$days giorni',
      one: '$days giorno',
      zero: 'Oggi',
    );
    return 'FISSATO · $_temp0';
  }

  @override
  String get seeAll => 'Vedi tutto';

  @override
  String get homeActiveLists => 'Liste attive';

  @override
  String get homeUpcoming => 'In arrivo';

  @override
  String get homeRecentActivity => 'Attività recente';

  @override
  String homeSpentTogether(String month) {
    return 'Speso insieme a $month';
  }

  @override
  String homeSpent(String month) {
    return 'Speso a $month';
  }

  @override
  String get homeInviteTitle => 'Fatto per due';

  @override
  String get homeInviteBody =>
      'Invita il tuo partner e condividete tutto ciò che hai aggiunto qui.';

  @override
  String get homeInviteAction => 'Invita';

  @override
  String get homeInviteDismiss => 'Chiudi';

  @override
  String homeExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese',
      one: '1 spesa',
    );
    return '$_temp0';
  }

  @override
  String activityAddedItem(String name, String item, String list) {
    return '$name ha aggiunto $item a $list';
  }

  @override
  String activityAddedItems(String name, int count, String list) {
    return '$name ha aggiunto $count elementi a $list';
  }

  @override
  String activityCheckedItem(String name, String item, String list) {
    return '$name ha spuntato $item in $list';
  }

  @override
  String activityCheckedItems(String name, int count, String list) {
    return '$name ha spuntato $count elementi in $list';
  }

  @override
  String checkedByCaption(String name) {
    return 'da $name';
  }

  @override
  String activityLoggedExpense(String name, String amount) {
    return '$name ha registrato $amount';
  }

  @override
  String activityLoggedExpenseIn(String name, String amount, String category) {
    return '$name ha registrato $amount · $category';
  }

  @override
  String activityAddedEvent(String name, String title, String date) {
    return '$name ha aggiunto $title il $date';
  }

  @override
  String partnerActive(String name, String ago) {
    return 'Attività di $name $ago';
  }

  @override
  String partnerJoined(String name) {
    return 'Ora c’è anche $name';
  }

  @override
  String get partnerJoinedGeneric => 'Ora c’è anche il tuo partner';

  @override
  String partnerDeletedAccount(String name) {
    return '$name ha eliminato il suo account. Le tue liste, i soldi e le date sono ancora qui.';
  }

  @override
  String get partnerDeletedAccountGeneric =>
      'Il tuo partner ha eliminato il suo account. Le tue liste, i soldi e le date sono ancora qui.';

  @override
  String get pinHintTitle => 'Fissa un evento';

  @override
  String get pinHintBody =>
      'Fissa una data in Calendario e comparirà qui come conto alla rovescia.';

  @override
  String get openCalendar => 'Apri Calendario';

  @override
  String get relativeJustNow => 'adesso';

  @override
  String relativeMinutesAgo(int count) {
    return '$count min fa';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count h fa';
  }

  @override
  String get relativeYesterday => 'ieri';

  @override
  String relativeDaysAgo(int count) {
    return '$count giorni fa';
  }

  @override
  String get splashOffline => 'Impossibile raggiungere il server. Riprovo…';

  @override
  String get splashRetry => 'Riprova';

  @override
  String countdownDaysShort(int days) {
    return '$days g';
  }

  @override
  String get countdownTomorrow => 'Domani';

  @override
  String get pinnedLabel => 'Fissato';

  @override
  String get syncDone => 'Sincronizzato';

  @override
  String get budget => 'Budget';

  @override
  String get budgetOptional => 'Budget (facoltativo)';

  @override
  String get budgetNone => 'Nessun budget';

  @override
  String get budgetSet => 'Imposta budget';

  @override
  String get budgetEdit => 'Modifica budget';

  @override
  String get budgetRemove => 'Rimuovi budget';

  @override
  String get budgetSpentSoFar => 'Speso finora';

  @override
  String budgetOf(String spent, String budget) {
    return '$spent su $budget';
  }

  @override
  String budgetRemaining(String amount) {
    return '$amount rimanenti';
  }

  @override
  String budgetOverBy(String amount) {
    return '$amount oltre il budget';
  }

  @override
  String budgetSemantics(
    String budget,
    String spent,
    String planned,
    String status,
  ) {
    return 'Budget $budget. $spent spesi, $planned previsti. $status';
  }

  @override
  String get delete => 'Elimina';

  @override
  String get doneAction => 'Fatto';

  @override
  String get swipeDeleteHint => 'Scorri a sinistra per eliminare';

  @override
  String get deleteItemConfirmTitle => 'Eliminare questo elemento?';

  @override
  String get deleteItemConfirmBody => 'Verrà rimosso per entrambi.';

  @override
  String get deleteConfirmBodySolo => 'Verrà rimosso.';

  @override
  String get itemSaved => 'Salvato';

  @override
  String get itemTitleHint => 'Elemento';

  @override
  String get itemNotesHint => 'Aggiungi note';

  @override
  String get chipPrice => 'Prezzo';

  @override
  String get chipPriceRemove => 'Rimuovi prezzo';

  @override
  String get chipAssignee => 'Assegnatario';

  @override
  String get chipLink => 'Link';

  @override
  String get dueTomorrow => 'Domani';

  @override
  String get dueThisWeekend => 'Questo weekend';

  @override
  String get dueNextWeek => 'Prossima settimana';

  @override
  String get dueCalendar => 'Scegli una data';

  @override
  String get dueDateTitle => 'Scadenza';

  @override
  String get assigneeTitle => 'Assegnato a';

  @override
  String get linkTitle => 'Link';

  @override
  String get settingsLanguageSection => 'LINGUA';

  @override
  String get settingsLanguageSystem => 'Lingua del dispositivo';

  @override
  String get onboardingTitle => 'Prepariamo il vostro spazio';

  @override
  String get onboardingShoppingList => 'Crea una lista della spesa';

  @override
  String get onboardingExpense => 'Registra una spesa condivisa';

  @override
  String get onboardingExpenseSolo => 'Registra una spesa';

  @override
  String get onboardingEvent => 'Aggiungi una data da ricordare';

  @override
  String get onboardingSkip => 'Salta per ora';

  @override
  String get onboardingShoppingListName => 'Spesa';

  @override
  String settingsCurrencyChangeTitle(String code) {
    return 'Cambiare la valuta in $code?';
  }

  @override
  String settingsCurrencyChangeBody(String name) {
    return 'Entrambi vedrete gli importi in $name. Gli importi esistenti non vengono convertiti.';
  }

  @override
  String settingsCurrencyChangeBodySolo(String name) {
    return 'Gli importi saranno mostrati in $name. Gli importi esistenti non vengono convertiti.';
  }

  @override
  String get settingsCurrencyChangeConfirm => 'Cambia';

  @override
  String get settingsCurrencyOffline =>
      'Sei offline. Connettiti a internet per cambiare la valuta.';

  @override
  String get oftenAdded => 'Aggiunti spesso';

  @override
  String get startShopping => 'Inizia la spesa';

  @override
  String shoppingProgress(int done, int total) {
    return '$done su $total';
  }

  @override
  String get shoppingInCart => 'Nel carrello';

  @override
  String get shoppingAllDone => 'Tutto fatto';

  @override
  String get shoppingAllDoneBody => 'Hai preso tutto.';

  @override
  String get shoppingFinish => 'Termina';

  @override
  String get logAsExpense => 'Registra come spesa';

  @override
  String listExpenseNote(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      many: '$count elementi',
      one: '1 elemento',
    );
    return '$name · $_temp0';
  }

  @override
  String get expenseLogged => 'Spesa registrata';

  @override
  String get clearTickedItems => 'Rimuovi gli elementi spuntati';

  @override
  String itemsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi rimossi',
      many: '$count elementi rimossi',
      one: '1 elemento rimosso',
    );
    return '$_temp0';
  }

  @override
  String get shoppingEmpty => 'Non resta nulla da comprare';

  @override
  String get overviewEntryTitle => 'Panoramica delle spese';

  @override
  String get overviewEntrySubtitle => 'Per categoria e per chi ha pagato';

  @override
  String get overviewTitle => 'Spese';

  @override
  String get overviewTotalCaption => 'TOTALE SPESO';

  @override
  String get overviewFirstMonth => 'Primo mese';

  @override
  String overviewLess(String amount, String month) {
    return '$amount in meno rispetto a $month';
  }

  @override
  String overviewMore(String amount, String month) {
    return '$amount in più rispetto a $month';
  }

  @override
  String overviewSame(String month) {
    return 'Come $month';
  }

  @override
  String get overviewByCategory => 'Per categoria';

  @override
  String get overviewUncategorized => 'Senza categoria';

  @override
  String get overviewWhoPaid => 'Chi ha pagato';

  @override
  String overviewYouPaid(String amount) {
    return 'Hai pagato $amount';
  }

  @override
  String overviewPartnerPaid(String name, String amount) {
    return '$name ha pagato $amount';
  }

  @override
  String overviewSharedPaid(String amount) {
    return 'Condiviso $amount';
  }

  @override
  String get overviewDaily => 'Ritmo giornaliero';

  @override
  String overviewEmptyTitle(String month) {
    return 'Nessuna spesa a $month';
  }

  @override
  String get overviewEmptyBody => 'Aggiungi una spesa e comparirà qui.';

  @override
  String get overviewPrevMonth => 'Mese precedente';

  @override
  String get overviewNextMonth => 'Mese successivo';

  @override
  String overviewCategorySemantics(String name, int percent) {
    return '$name $percent per cento';
  }

  @override
  String overviewChartSemantics(String summary) {
    return 'Spese per categoria: $summary';
  }

  @override
  String overviewDailySemantics(int day) {
    return 'Spese giornaliere, il massimo il giorno $day';
  }

  @override
  String get shortcutAddToList => 'Aggiungi alla lista';

  @override
  String get shortcutLogExpense => 'Registra spesa';

  @override
  String get shortcutAddEvent => 'Aggiungi evento';

  @override
  String get shortcutStartShopping => 'Inizia la spesa';

  @override
  String deepLinkItemAdded(String item, String list) {
    return '$item aggiunto a $list';
  }

  @override
  String get widgetWhenToday => 'Oggi';

  @override
  String get widgetWhenTomorrow => 'Domani';

  @override
  String widgetWhenInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tra $count giorni',
      many: 'Tra $count giorni',
      one: 'Tra $count giorno',
    );
    return '$_temp0';
  }

  @override
  String get widgetNoUpcoming => 'Nessuna data in arrivo';

  @override
  String get widgetNoUpcomingHint => 'Pianificate qualcosa insieme.';

  @override
  String get widgetNoUpcomingHintSolo => 'Aggiungi una data per vederla qui.';

  @override
  String get widgetNotPaired => 'Non ancora collegato';

  @override
  String get widgetNoLists => 'Ancora nessuna lista';

  @override
  String get widgetListDone => 'Non resta nulla da prendere';

  @override
  String widgetMore(int count) {
    return '+$count altri';
  }

  @override
  String pushPrimerTitle(String name) {
    return 'Vuoi un avviso quando $name aggiunge qualcosa?';
  }

  @override
  String get pushPrimerTitleNoName =>
      'Vuoi un avviso quando il tuo partner aggiunge qualcosa?';

  @override
  String get pushPrimerBody =>
      'Ti avviseremo su liste, spese e programmi condivisi. Scegli tu cosa ricevere e puoi impostare le ore di silenzio.';

  @override
  String get pushPrimerAccept => 'Attiva';

  @override
  String get pushPrimerDecline => 'Non ora';

  @override
  String get pushToastOpen => 'Apri';

  @override
  String get settingsNotificationsSection => 'NOTIFICHE';

  @override
  String get notifEnabled => 'Notifiche';

  @override
  String get notifLists => 'Modifiche alle liste';

  @override
  String get notifExpenses => 'Spese';

  @override
  String get notifCalendar => 'Calendario';

  @override
  String get notifQuietHours => 'Ore di silenzio';

  @override
  String get notifQuietFrom => 'Dalle';

  @override
  String get notifQuietTo => 'Alle';

  @override
  String get notifQuietHint => 'Nessuna notifica tra questi orari.';

  @override
  String get notifSystemOff =>
      'Le notifiche di Oboje sono disattivate nelle impostazioni del telefono. Puoi consentirle lì quando vuoi.';

  @override
  String get plusHeroSubtitle => 'per voi due';

  @override
  String get plusHeroSubtitleSolo =>
      'per te, e per il tuo partner quando si unisce';

  @override
  String get plusBadge => 'Plus';

  @override
  String get plusBenefitsTitle => 'Cosa ottieni';

  @override
  String get plusBenefitPhotos => 'Foto su voci e ricevute';

  @override
  String get plusBenefitBudgets => 'Budget per liste e categorie';

  @override
  String get plusBenefitOverview =>
      'Panoramica delle spese, tendenze ed esportazione CSV';

  @override
  String get plusBenefitGoals => 'Più di un obiettivo di risparmio';

  @override
  String get plusBenefitWidgets => 'Widget nella schermata Home';

  @override
  String get plusBenefitPhoneCalendars =>
      'Sincronizzazione bidirezionale con il calendario del telefono';

  @override
  String get plusBenefitAppIcons => 'Icone dell’app alternative';

  @override
  String get plusPlanYearly => 'Annuale';

  @override
  String get plusPlanMonthly => 'Mensile';

  @override
  String get plusSavePercent => 'Risparmia il 37%';

  @override
  String plusPricePerYear(String price) {
    return '$price/anno';
  }

  @override
  String plusPricePerMonth(String price) {
    return '$price/mese';
  }

  @override
  String get plusPlaceholderYearlyPrice => '29,99 €';

  @override
  String get plusPlaceholderMonthlyPrice => '3,99 €';

  @override
  String get plusStartTrial => 'Inizia la prova gratuita di 7 giorni';

  @override
  String get plusComingSoon => 'In arrivo';

  @override
  String get plusRestore => 'Ripristina acquisti';

  @override
  String get plusSmallPrint =>
      'L’abbonamento si rinnova automaticamente finché non lo annulli. Puoi annullarlo in qualsiasi momento dalle impostazioni di App Store o Google Play.';

  @override
  String get plusTerms => 'Termini';

  @override
  String get plusPrivacy => 'Privacy';

  @override
  String get plusReassurance => 'Un solo abbonamento copre entrambi';

  @override
  String get plusReassuranceSolo =>
      'Quando il tuo partner si unisce, Plus copre entrambi';

  @override
  String get plusNoticeUnavailable =>
      'Gli acquisti non sono ancora disponibili.';

  @override
  String get plusNoticeRestored => 'Acquisti ripristinati.';

  @override
  String get plusNoticeNothingToRestore => 'Niente da ripristinare.';

  @override
  String get plusNoticeFailed => 'Qualcosa è andato storto. Riprova.';

  @override
  String get plusSubscribe => 'Abbonati';

  @override
  String get plusNoticeNetwork =>
      'Nessuna connessione. Controlla internet e riprova.';

  @override
  String get plusNoticeNotAllowed =>
      'Gli acquisti non sono consentiti su questo dispositivo o account.';

  @override
  String get plusNoticePending =>
      'Il tuo acquisto è in attesa di approvazione.';

  @override
  String plusSettingsActiveUntil(String date) {
    return 'Attivo fino al $date';
  }

  @override
  String get plusSettingsFree => 'Gratis';

  @override
  String get plusGoalLockedHint =>
      'Un secondo obiettivo di risparmio fa parte di Oboje Plus';

  @override
  String get widgetLocked => 'Sblocca con Oboje Plus';

  @override
  String get monthlyBudgetTitle => 'Budget di questo mese';

  @override
  String get monthlyBudgetEmptyPrompt => 'Imposta un limite mensile';

  @override
  String get monthlyBudgetSheetTitle => 'Limite mensile';

  @override
  String get monthlyBudgetRemove => 'Rimuovi limite';

  @override
  String monthlyBudgetOfLimit(String limit) {
    return 'su $limit';
  }

  @override
  String monthlyBudgetLeft(String amount) {
    return '$amount rimanenti';
  }

  @override
  String monthlyBudgetOver(String amount) {
    return '$amount oltre';
  }

  @override
  String monthlyBudgetDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni rimasti',
      one: '1 giorno rimasto',
    );
    return '$_temp0';
  }

  @override
  String monthlyBudgetPerDay(String amount) {
    return '≈ $amount al giorno';
  }

  @override
  String monthlyBudgetLeftThisMonth(String amount) {
    return '$amount rimanenti questo mese';
  }

  @override
  String monthlyBudgetLeftAfterThis(String amount) {
    return '$amount rimanenti dopo questa';
  }

  @override
  String monthlyBudgetOverTheLimit(String amount) {
    return '$amount oltre il limite';
  }

  @override
  String get monthlyBudgetOffline =>
      'Sei offline. Connettiti a internet per aggiornare il limite mensile.';

  @override
  String monthlyBudgetSemantics(String spent, String limit, String status) {
    return 'Budget di questo mese: $spent spesi su $limit, $status';
  }

  @override
  String get settingsAboutSection => 'INFORMAZIONI';

  @override
  String get whatsNewTitle => 'Novità';

  @override
  String whatsNewSheetTitle(String version) {
    return 'Novità della versione $version';
  }

  @override
  String get whatsNewGotIt => 'Capito';

  @override
  String whatsNewVersionLabel(String version) {
    return 'Versione $version';
  }

  @override
  String get whatsNew110CalendarSyncTitle =>
      'Sincronizza con il calendario del telefono';

  @override
  String get whatsNew110CalendarSyncBody =>
      'Gli eventi condivisi finiscono nel calendario che scegli, e le modifiche fatte lì tornano in Oboje.';

  @override
  String get whatsNew110MoneyToolsTitle => 'Spese più chiare';

  @override
  String get whatsNew110MoneyToolsBody =>
      'Budget per categoria con avviso all’80% e al 100%, andamento su più mesi ed esportazione CSV.';

  @override
  String get whatsNew110ReceiptArchiveTitle => 'Archivio ricevute';

  @override
  String get whatsNew110ReceiptArchiveBody =>
      'Tutte le ricevute in un unico posto, con la scadenza della garanzia e un promemoria un mese prima.';

  @override
  String get whatsNew110BudgetTitle => 'Limite di spesa mensile';

  @override
  String get whatsNew110BudgetBody =>
      'Imposta un limite mensile in Soldi e vedi quanto resta mentre aggiungi le spese.';

  @override
  String get whatsNew110ReceiptTitle => 'Scansiona ricevute';

  @override
  String get whatsNew110ReceiptBody =>
      'Fotografa una ricevuta per compilare totale e data: la foto resta allegata alla spesa.';

  @override
  String get whatsNew110ScanListTitle => 'Scansiona una lista della spesa';

  @override
  String get whatsNew110ScanListBody =>
      'Fotografa una lista scritta a mano e gli articoli vengono aggiunti subito alla tua lista.';

  @override
  String get whatsNew110CalendarWidgetsTitle => 'Widget del calendario';

  @override
  String get whatsNew110CalendarWidgetsBody =>
      'Il prossimo appuntamento in un widget piccolo, o la settimana in arrivo in uno più grande.';

  @override
  String get whatsNew110WeeklyCheckInTitle => 'Check-in settimanale';

  @override
  String get whatsNew110WeeklyCheckInBody =>
      'Un breve sguardo alla vostra settimana condivisa, ogni domenica.';

  @override
  String get whatsNew110MomentsTitle => 'Piccoli grazie e riepilogo mensile';

  @override
  String get whatsNew110MomentsBody =>
      'Invia un grazie veloce e guarda nel riepilogo mensile cosa avete fatto insieme.';

  @override
  String get whatsNew110CalendarFixesTitle => 'Correzioni del calendario';

  @override
  String get whatsNew110CalendarFixesBody =>
      'Gli eventi mantengono la data scelta e i conti alla rovescia sono precisi.';

  @override
  String get widgetNothingPlanned => 'Nulla in programma';

  @override
  String get widgetAddDateHint => 'Aggiungi una data';

  @override
  String get thanksAction => 'Grazie';

  @override
  String get thanksDone => 'Ringraziato';

  @override
  String activityThankedYou(String name, String what) {
    return '$name ti ha ringraziato per $what';
  }

  @override
  String activityThankedYouPlain(String name) {
    return '$name ti ha ringraziato';
  }

  @override
  String get notifThanks => 'Ringraziamenti';

  @override
  String recapTitleTogether(String month) {
    return 'Il vostro $month insieme';
  }

  @override
  String recapTitleSolo(String month) {
    return 'Il tuo $month';
  }

  @override
  String get recapCardSubtitle => 'Guardate com’è andata';

  @override
  String get recapCardSubtitleSolo => 'Guarda com’è andata';

  @override
  String get recapDismiss => 'Nascondi riepilogo';

  @override
  String get recapIntroBody => 'Ecco cosa avete fatto voi due.';

  @override
  String get recapIntroBodySolo => 'Uno sguardo indietro solo per te.';

  @override
  String recapDatesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'appuntamenti in calendario',
      one: 'appuntamento in calendario',
    );
    return '$_temp0';
  }

  @override
  String recapTickedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'voci completate',
      one: 'voce completata',
    );
    return '$_temp0';
  }

  @override
  String recapListsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'liste completate',
      one: 'lista completata',
    );
    return '$_temp0';
  }

  @override
  String get recapSpentTogether => 'spesi insieme';

  @override
  String get recapSpent => 'spesi';

  @override
  String get recapWhereItWent => 'Dove sono finiti i soldi';

  @override
  String recapChangeLess(int percent) {
    return '$percent% in meno rispetto al mese prima';
  }

  @override
  String recapChangeMore(int percent) {
    return '$percent% in più rispetto al mese prima';
  }

  @override
  String get recapChangeSame => 'Più o meno come il mese prima';

  @override
  String recapGoalAt(String name, int percent) {
    return '$name è al $percent%';
  }

  @override
  String recapGoalSaved(String amount) {
    return '$amount risparmiati nel mese';
  }

  @override
  String recapGoalReached(String name) {
    return 'Obiettivo raggiunto: $name';
  }

  @override
  String recapThanksLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ringraziamenti scambiati',
      one: 'ringraziamento scambiato',
    );
    return '$_temp0';
  }

  @override
  String recapHighlightBusiestWeek(String range) {
    return 'La settimana più intensa è stata $range';
  }

  @override
  String recapHighlightTopList(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci',
      one: '1 voce',
    );
    return 'Più completata: $name ($_temp0)';
  }

  @override
  String get recapYou => 'Tu';

  @override
  String get recapDone => 'Fatto';

  @override
  String get goalCelebrationTitle => 'Obiettivo raggiunto!';

  @override
  String goalCelebrationBody(String name) {
    return 'Avete raggiunto $name insieme.';
  }

  @override
  String goalCelebrationBodySolo(String name) {
    return 'Hai raggiunto $name.';
  }

  @override
  String get goalCelebrationButton => 'Ottimo';

  @override
  String get checkinCardTitle => 'La vostra settimana condivisa';

  @override
  String get checkinCardTitleSolo => 'La tua settimana';

  @override
  String get checkinCardBody =>
      'Guarda la settimana appena passata e quella in arrivo. Bastano due minuti.';

  @override
  String get checkinCardAction => 'Inizia';

  @override
  String get checkinSkip => 'Salta';

  @override
  String get checkinLoadError =>
      'Non siamo riusciti a preparare la tua settimana. Riprova tra un momento.';

  @override
  String get checkinSectionGoals => 'Obiettivi di risparmio';

  @override
  String get checkinWeekHeadline => 'Ecco la vostra settimana condivisa';

  @override
  String get checkinWeekHeadlineSolo => 'Ecco la tua settimana';

  @override
  String checkinEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventi',
      one: '1 evento',
    );
    return '$_temp0 in calendario';
  }

  @override
  String checkinMore(int count) {
    return '+$count altri';
  }

  @override
  String checkinTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi spuntati',
      one: '1 elemento spuntato',
    );
    return '$_temp0';
  }

  @override
  String checkinTickedSplit(int me, int partner, String name) {
    return 'Tu: $me · $name: $partner';
  }

  @override
  String checkinAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuovi elementi aggiunti',
      one: '1 nuovo elemento aggiunto',
    );
    return '$_temp0';
  }

  @override
  String checkinMoneyHeadline(String amount) {
    return '$amount spesi questa settimana';
  }

  @override
  String checkinMoneyExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese',
      one: '1 spesa',
    );
    return 'in $_temp0';
  }

  @override
  String checkinMoneyTop(String category, String amount) {
    return 'Categoria principale: $category ($amount)';
  }

  @override
  String checkinBudgetLeft(String amount, String month, String perDay) {
    return 'Restano $amount per il resto di $month, ≈ $perDay al giorno';
  }

  @override
  String checkinBudgetLeftOnly(String amount, String month) {
    return 'Restano $amount per il resto di $month';
  }

  @override
  String checkinBudgetOver(String amount, String month) {
    return '$amount oltre il limite di $month';
  }

  @override
  String checkinBudgetUsedUp(String month) {
    return 'Il limite di $month è esaurito';
  }

  @override
  String get checkinGoalsHeadline => 'A che punto sono i tuoi obiettivi';

  @override
  String checkinGoalDelta(String amount) {
    return '$amount questa settimana';
  }

  @override
  String checkinGoalProgress(int percent) {
    return '$percent% raggiunto';
  }

  @override
  String get checkinGoalReached => 'Obiettivo raggiunto';

  @override
  String get checkinGoalCrossed => 'Raggiunto questa settimana';

  @override
  String get checkinAheadHeadline => 'Uno sguardo alla settimana in arrivo';

  @override
  String get checkinAheadEvents => 'Eventi';

  @override
  String get checkinAheadPayments => 'Pagamenti in scadenza';

  @override
  String get checkinAheadItems => 'Elementi in scadenza';

  @override
  String get checkinQuietTitle => 'Una settimana tranquilla';

  @override
  String get checkinQuietBody =>
      'Non c’è molto da raccontare, e va benissimo così. Goditi la calma.';

  @override
  String get checkinDoneTitle => 'Tutto sotto controllo';

  @override
  String get checkinDoneBody => 'Ci vediamo domenica prossima.';

  @override
  String get checkinNotificationTitle =>
      'La vostra settimana condivisa è pronta';

  @override
  String get checkinNotificationTitleSolo => 'La tua settimana è pronta';

  @override
  String get checkinNotificationBody =>
      'Prenditi due minuti per guardare indietro e avanti.';

  @override
  String get notifWeeklyCheckin => 'Check-in settimanale la domenica';

  @override
  String get plusBenefitScan => 'Scansione di ricevute e liste';

  @override
  String get plusBenefitReceipts =>
      'Archivio ricevute e promemoria della garanzia';

  @override
  String get scanReceiptAction => 'Scansiona ricevuta';

  @override
  String get scanListAction => 'Scansiona una lista';

  @override
  String get scanReading => 'Lettura…';

  @override
  String get scanReceiptFilledBoth =>
      'Importo e data compilati dalla ricevuta. Controllali prima di salvare.';

  @override
  String get scanReceiptFilledAmount =>
      'Importo compilato dalla ricevuta. Controllalo prima di salvare.';

  @override
  String get scanReceiptNoTotal =>
      'Non abbiamo trovato il totale sulla ricevuta. Inseriscilo tu; la foto resta con la spesa.';

  @override
  String get scanListNoItems =>
      'Non abbiamo trovato articoli nella foto. Prova con una foto più nitida.';

  @override
  String get scanListReviewTitle => 'Articoli trovati';

  @override
  String get scanListReviewHint =>
      'Modifica o deseleziona ciò che non ti serve.';

  @override
  String scanListAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count articoli',
      one: 'Aggiungi 1 articolo',
    );
    return '$_temp0';
  }

  @override
  String get scanFeedbackQuestion => 'La scansione è corretta?';

  @override
  String get scanFeedbackThanks => 'Grazie per avercelo detto!';

  @override
  String get scanFeedbackGood => 'Sì, è corretta';

  @override
  String get scanFeedbackBad => 'No, è sbagliata';

  @override
  String get scanFeedbackAddComment => 'Aggiungi un commento';

  @override
  String get scanFeedbackEditComment => 'Modifica commento';

  @override
  String get scanFeedbackCommentTitle => 'Raccontaci di più';

  @override
  String get scanFeedbackCommentHint =>
      'Cosa è andato bene o male? Il negozio, la grafia, la lingua…';

  @override
  String get scanFeedbackSend => 'Invia';

  @override
  String get receiptAttachFailed =>
      'Salvato, ma non è stato possibile allegare la foto della ricevuta.';

  @override
  String get receiptPhotoLoadFailed =>
      'Impossibile caricare questa foto. Controlla la connessione e riprova.';

  @override
  String get receiptsTitle => 'Ricevute';

  @override
  String get receiptsSearchHint => 'Cerca ricevute';

  @override
  String get receiptsAllMonths => 'Tutti i mesi';

  @override
  String get receiptsMonthPickerTitle => 'Filtra per mese';

  @override
  String get receiptsEmptyTitle => 'Ancora nessuna ricevuta';

  @override
  String get receiptsEmptyBody =>
      'Le foto che alleghi alle spese o scatti scansionando una ricevuta appariranno qui.';

  @override
  String get receiptsFilteredEmptyTitle => 'Nessuna ricevuta trovata';

  @override
  String get receiptsFilteredEmptyBody =>
      'Prova a cancellare la ricerca o i filtri.';

  @override
  String get receiptsClearFilters => 'Cancella filtri';

  @override
  String get receiptsOpenExpense => 'Apri spesa';

  @override
  String get warrantiesTitle => 'Garanzie';

  @override
  String allWarrantiesRow(int count) {
    return 'Tutte le garanzie ($count)';
  }

  @override
  String get allWarrantiesTitle => 'Tutte le garanzie';

  @override
  String get warrantiesActiveSection => 'Attive';

  @override
  String get warrantiesExpiredSection => 'Scadute';

  @override
  String get warrantyEndsToday => 'Scade oggi';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni rimanenti',
      one: '1 giorno rimanente',
    );
    return '$_temp0';
  }

  @override
  String warrantyMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi rimanenti',
      one: '1 mese rimanente',
    );
    return '$_temp0';
  }

  @override
  String warrantyYearsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni rimanenti',
      one: '1 anno rimanente',
    );
    return '$_temp0';
  }

  @override
  String get warrantyExpired => 'Scaduta';

  @override
  String get warrantyChip => 'Garanzia';

  @override
  String warrantyUntil(String date) {
    return 'Garanzia fino al $date';
  }

  @override
  String get warrantyPickerTitle => 'Garanzia';

  @override
  String get warrantyPreset1Year => '1 anno';

  @override
  String get warrantyPreset2Years => '2 anni';

  @override
  String get warrantyPreset3Years => '3 anni';

  @override
  String get warrantyPickDate => 'Scegli una data';

  @override
  String get warrantyRemove => 'Rimuovi garanzia';

  @override
  String get warrantyNotificationTitle => 'Garanzia in scadenza';

  @override
  String warrantyNotificationBody(String title, String date) {
    return 'La garanzia per $title scade il $date';
  }

  @override
  String get categoryActionRename => 'Rinomina';

  @override
  String get categoryActionSetBudget => 'Imposta budget mensile';

  @override
  String get categoryActionEditBudget => 'Modifica budget mensile';

  @override
  String get categoryActionDelete => 'Elimina';

  @override
  String categoryBudgetSheetTitle(String category) {
    return 'Budget per $category';
  }

  @override
  String get categoryBudgetRemove => 'Rimuovi budget';

  @override
  String get categoryBudgetsTitle => 'Budget per categoria';

  @override
  String get categoryBudgetsSeeAll => 'Vedi tutti';

  @override
  String categoryBudgetPreviewLeft(String category, String amount) {
    return '$category: $amount rimasti questo mese';
  }

  @override
  String categoryBudgetPreviewLeftAfter(String category, String amount) {
    return '$category: $amount rimasti dopo questa spesa';
  }

  @override
  String categoryBudgetPreviewOver(String category, String amount) {
    return '$category: $amount oltre il budget';
  }

  @override
  String get categoryBudgetAlertTitle => 'Avviso budget';

  @override
  String categoryBudgetAlert80(String category) {
    return '$category: 80% del budget mensile usato';
  }

  @override
  String categoryBudgetAlert100(String category) {
    return '$category: 100% del budget mensile raggiunto';
  }

  @override
  String get notifBudgetAlerts => 'Avvisi di budget';

  @override
  String get trendsTitle => 'Andamento';

  @override
  String get trendsRange6 => '6 mesi';

  @override
  String get trendsRange12 => '12 mesi';

  @override
  String get trendsAllCategories => 'Tutte';

  @override
  String trendsMoreThanAverage(String amount, int months) {
    return '$amount in più rispetto alla media di $months mesi';
  }

  @override
  String trendsLessThanAverage(String amount, int months) {
    return '$amount in meno rispetto alla media di $months mesi';
  }

  @override
  String trendsSameAsAverage(int months) {
    return 'In linea con la media di $months mesi';
  }

  @override
  String trendsAverageLabel(String amount) {
    return 'Media $amount';
  }

  @override
  String trendsEmptyCaption(int months) {
    return 'Nessuna spesa negli ultimi $months mesi';
  }

  @override
  String trendsBarSemantics(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get exportTransactionsAction => 'Esporta transazioni';

  @override
  String get exportRangeThisMonth => 'Questo mese';

  @override
  String get exportRangeLast3Months => 'Ultimi 3 mesi';

  @override
  String get exportRangeThisYear => 'Quest’anno';

  @override
  String get exportRangeEverything => 'Tutto';

  @override
  String get exportFailed =>
      'Impossibile creare il file di esportazione. Riprova.';

  @override
  String get csvColDate => 'Data';

  @override
  String get csvColType => 'Tipo';

  @override
  String get csvColCategory => 'Categoria';

  @override
  String get csvColNote => 'Titolo / Nota';

  @override
  String get csvColAmount => 'Importo';

  @override
  String get csvColCurrency => 'Valuta';

  @override
  String get csvColPaidBy => 'Pagato da';

  @override
  String get csvColFund => 'Fondo';

  @override
  String get csvColReceipt => 'Ricevuta';

  @override
  String get csvColWarrantyUntil => 'Garanzia fino al';

  @override
  String get csvTypeExpense => 'Spesa';

  @override
  String get csvTypeIncome => 'Entrata';

  @override
  String get csvTypeFundDeposit => 'Versamento nel fondo';

  @override
  String get csvTypeFundWithdrawal => 'Prelievo dal fondo';

  @override
  String get csvYes => 'Sì';

  @override
  String get csvNo => 'No';

  @override
  String get trendsTooNewCaption => 'L’andamento si completa mese dopo mese';

  @override
  String get phoneExportNewCalendarNotGoogle =>
      'Non compare in Google Calendar. Per vederli lì, scegli un calendario Google qui sotto.';

  @override
  String phoneExportNotInGoogle(String name) {
    return 'Gli eventi di Oboje vanno in “$name”, che Google Calendar non mostra. Usa un calendario Google per vederli anche lì.';
  }

  @override
  String get phoneExportMoveToGoogle => 'Usa un calendario Google';

  @override
  String get calendarSyncTooltip => 'Sincronizza con il tuo calendario';

  @override
  String get calendarSyncSheetTitle => 'Sincronizzazione calendario';

  @override
  String get calendarSyncSheetHint =>
      'Mostra i calendari del telefono in Oboje e aggiungi gli eventi di Oboje a Google, iCloud o un altro calendario di questo telefono. Le modifiche fatte lì tornano in Oboje.';
}
