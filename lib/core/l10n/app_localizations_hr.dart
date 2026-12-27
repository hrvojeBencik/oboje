// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class AppLocalizationsHr extends AppLocalizations {
  AppLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get appName => 'Oboje';

  @override
  String get tabHome => 'Početna';

  @override
  String get tabLists => 'Popisi';

  @override
  String get tabFinance => 'Novac';

  @override
  String get tabCalendar => 'Kalendar';

  @override
  String get emptyHomeTitle => 'Sve je spremno';

  @override
  String get emptyHomeBody => 'Dodaj popis, trošak ili datum gumbom +.';

  @override
  String get quickAddTitle => 'Dodaj';

  @override
  String get quickAddExpense => 'Trošak';

  @override
  String get quickAddExpenseHint => 'Iznos, kategorija, tko je platio';

  @override
  String get quickAddListItem => 'Stavka popisa';

  @override
  String get quickAddListItemHint => 'U bilo koji tvoj popis';

  @override
  String get quickAddEvent => 'Događaj';

  @override
  String get quickAddEventHint => 'Datum, vrijeme, po želji istaknuto';

  @override
  String get emptyListsTitle => 'Još nema popisa';

  @override
  String get emptyListsBody =>
      'Napravi jedan i pojavit će se i na mobitelu druge osobe.';

  @override
  String get emptyListsBodySolo => 'Napravi jedan i počni kvačiti stavke.';

  @override
  String get emptyListsAction => 'Novi popis';

  @override
  String get listsTitle => 'Popisi';

  @override
  String get newList => 'Novi popis';

  @override
  String get listName => 'Naziv popisa';

  @override
  String get listTypeLabel => 'Vrsta';

  @override
  String get listTypeSimple => 'Jednostavan';

  @override
  String get listTypeSimpleHint => 'Brza provjerna lista';

  @override
  String get listTypeComplex => 'Složen';

  @override
  String get listTypeComplexHint => 'Bilješke, fotografije, cijena, rokovi';

  @override
  String get templateStartFrom => 'Kreni od predloška';

  @override
  String templateItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stavki',
      few: '$count stavke',
      one: '$count stavka',
    );
    return '$_temp0';
  }

  @override
  String get templateGroceries => 'Tjedna kupnja';

  @override
  String get templateGroceriesItems =>
      'Mlijeko|Kruh|Jaja|Voće|Povrće|Kava|Tjestenina|Sir|Toaletni papir';

  @override
  String get templateTrip => 'Pakiranje za put';

  @override
  String get templateTripItems =>
      'Putovnice|Punjači za mobitel|Četkice za zube|Lijekovi|Sunčane naočale|Kupaći kostimi|Adapter za struju|Grickalice za put|Nešto za čitanje';

  @override
  String get templateHosting => 'Večera za goste';

  @override
  String get templateHostingItems =>
      'Isplanirati jelovnik|Piće|Grickalice|Led|Pospremiti dnevni boravak|Dodatne stolice|Glazba|Svijeće';

  @override
  String get templateGifts => 'Ideje za poklone';

  @override
  String get templateGiftsItems =>
      'Knjiga koju bi voljeli|Ulaznice za koncert ili kazalište|Nešto toplo za obući|Zajednički izlet|Nešto za dom|Rukom pisana čestitka';

  @override
  String get templateMoving => 'Selidba';

  @override
  String get templateMovingItems =>
      'Dogovoriti prijevoz za selidbu|Kutije i ljepljiva traka|Označiti svaku kutiju|Promijeniti adresu|Preseliti internet|Očitati brojila|Očistiti stari stan|Vratiti ključeve';

  @override
  String get templateCleaning => 'Proljetno čišćenje';

  @override
  String get templateCleaningItems =>
      'Prozori|Hladnjak|Pećnica|Ormari|Ispod kreveta|Balkon|Zavjese|Pločice u kupaonici';

  @override
  String get create => 'Napravi';

  @override
  String itemsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Preostalo $count stavki',
      few: 'Preostale $count stavke',
      one: 'Preostala $count stavka',
      zero: 'Sve gotovo',
    );
    return '$_temp0';
  }

  @override
  String itemsDone(int done, int total) {
    return '$done od $total gotovo';
  }

  @override
  String estimatedSuffix(String amount) {
    return '$amount procj.';
  }

  @override
  String get listDeleted => 'Popis je izbrisan';

  @override
  String get undo => 'Poništi';

  @override
  String get addItem => 'Dodaj stavku';

  @override
  String get doneSection => 'Gotovo';

  @override
  String sharedWith(String name) {
    return 'dijeli se s: $name';
  }

  @override
  String get sharedWithPartner => 'dijeli se s drugom osobom';

  @override
  String get renameList => 'Preimenuj popis';

  @override
  String get deleteList => 'Izbriši popis';

  @override
  String deleteListConfirm(String name) {
    return 'Izbrisati „$name”? Ovo se ne može poništiti.';
  }

  @override
  String get itemDeleted => 'Stavka je izbrisana';

  @override
  String get photos => 'Fotografije';

  @override
  String get addPhoto => 'Dodaj fotografiju';

  @override
  String get takePhoto => 'Snimi fotografiju';

  @override
  String get chooseFromLibrary => 'Odaberi iz galerije';

  @override
  String get removePhoto => 'Ukloni fotografiju';

  @override
  String dueLabel(String date) {
    return 'rok: $date';
  }

  @override
  String get emptyFinanceTitle => 'Nema troškova ovog mjeseca';

  @override
  String get emptyFinanceBody => 'Dodirni + i dodaj trošak u tri sekunde.';

  @override
  String get emptyFinanceAction => 'Dodaj trošak';

  @override
  String get emptyCalendarTitle => 'Ništa nije planirano';

  @override
  String get emptyCalendarBody => 'Dodaj datum koji oboje trebate zapamtiti.';

  @override
  String get emptyCalendarBodySolo => 'Dodaj datum koji želiš zapamtiti.';

  @override
  String get emptyCalendarAction => 'Novi događaj';

  @override
  String get syncWaiting => 'Čeka sinkronizaciju';

  @override
  String get syncError =>
      'Neke promjene nisu spremljene. Nastavljamo pokušavati.';

  @override
  String get offlineBar =>
      'Izvan mreže · promjene će se sinkronizirati kasnije';

  @override
  String get welcomeTagline =>
      'Produktivnost u dvoje. Popisi, novac i planovi na jednom mjestu.';

  @override
  String get continueWithApple => 'Nastavi s Appleom';

  @override
  String get continueWithGoogle => 'Nastavi s Googleom';

  @override
  String get continueWithEmail => 'Nastavi s e-poštom';

  @override
  String get termsCaptionLead => 'Nastavkom prihvaćaš ';

  @override
  String get termsCaptionTerms => 'Uvjete korištenja';

  @override
  String get termsCaptionJoin => ' i ';

  @override
  String get termsCaptionPrivacy => 'Politiku privatnosti';

  @override
  String get termsCaptionEnd => '.';

  @override
  String get legalLinkFailed =>
      'Stranicu nije moguće otvoriti. Pokušaj ponovno.';

  @override
  String get emailAuthTitle => 'E-pošta';

  @override
  String get emailAuthSubtitle => 'Prijavi se ili izradi račun za vas dvoje.';

  @override
  String get showPassword => 'Prikaži lozinku';

  @override
  String get hidePassword => 'Sakrij lozinku';

  @override
  String get signIn => 'Prijava';

  @override
  String get signUp => 'Registracija';

  @override
  String get createAccount => 'Izradi račun';

  @override
  String get emailHint => 'E-pošta';

  @override
  String get passwordHint => 'Lozinka';

  @override
  String get forgotPassword => 'Zaboravljena lozinka?';

  @override
  String get resetEmailSent => 'Provjeri svoj sandučić.';

  @override
  String get invalidEmail => 'Unesi ispravnu e-adresu';

  @override
  String get passwordTooShort => 'Lozinka mora imati najmanje 8 znakova';

  @override
  String get continueLabel => 'Nastavi';

  @override
  String get profileSetupTitle => 'Postavi svoj profil';

  @override
  String get profileSetupNameHint => 'Tvoje ime';

  @override
  String get profilePhotoChange => 'Promijeni fotografiju';

  @override
  String get profilePhotoRemove => 'Ukloni fotografiju';

  @override
  String get profileNameRequired => 'Unesi svoje ime';

  @override
  String get genericError => 'Nešto je pošlo po zlu. Pokušaj ponovno.';

  @override
  String get pairingTitle => 'Pozovi partnera';

  @override
  String get pairingInviteSubtitle =>
      'Podijeli ovaj kod sa svojim partnerom. Kad ga unese, oboje ćete vidjeti sve što je ovdje. Vrijedi 24 sata.';

  @override
  String pairingExpiresCaption(String date) {
    return 'Istječe $date';
  }

  @override
  String get pairingNewCode => 'Istekao je. Dohvati novi kod';

  @override
  String get pairingShareInvite => 'Podijeli poziv';

  @override
  String get pairingCopyCode => 'Kopiraj kod';

  @override
  String pairingInviteMessage(String appName, String code) {
    return 'Pridruži mi se na aplikaciji $appName! Preuzmi je ovdje: https://oboje.app/get\nZatim odaberi „Imam kod” i unesi $code.';
  }

  @override
  String get pairingCodeCopied => 'Kod je kopiran';

  @override
  String get pairingHaveCode => 'Imam kod';

  @override
  String get pairingShowMyCode => 'Prikaži moj kod';

  @override
  String get pairingContinueSolo => 'Nastavi bez partnera';

  @override
  String get pairingCurrencyPickerTitle => 'Odaberi valutu';

  @override
  String get currencyPickerSearchHint => 'Traži po oznaci, nazivu ili simbolu';

  @override
  String get currencyPickerCommon => 'Uobičajene';

  @override
  String get currencyPickerAll => 'Sve valute';

  @override
  String get currencyPickerNoResults => 'Valuta nije pronađena';

  @override
  String get pairingEnterSubtitle =>
      'Unesi 6-znamenkasti kod koji ti je druga osoba poslala.';

  @override
  String get pairingConnect => 'Poveži';

  @override
  String get pairingInvalidCode => 'Taj kod nije ispravan';

  @override
  String get pairingExpired => 'Taj kod je istekao';

  @override
  String get pairingOwnCode => 'To je tvoj vlastiti kod';

  @override
  String get pairingAlreadyPaired => 'Već imaš aktivnu vezu';

  @override
  String get pairingCurrencyMismatch =>
      'Tvoj prostor i prostor druge osobe koriste različite valute pa se tvoj novac ne može prenijeti. Možeš početi ispočetka.';

  @override
  String get pairingSyncIncomplete =>
      'Tvoje promjene još nisu poslane. Provjeri vezu i pokušaj ponovno.';

  @override
  String get pairingUnknownError => 'Nešto je pošlo po zlu. Pokušaj ponovno.';

  @override
  String get guestStart => 'Počni bez računa';

  @override
  String get guestOrSignIn => 'ili se prijavi';

  @override
  String get guestAccountTitle => 'Napravi račun';

  @override
  String get guestAccountBodyInvite =>
      'Za pozivanje nekoga treba ti račun. Tvoji popisi, novac i datumi idu s tobom.';

  @override
  String get guestAccountBodyPlus =>
      'Za Oboje Plus treba ti račun. Tvoji popisi, novac i datumi idu s tobom.';

  @override
  String get guestAccountBodySettings =>
      'Tvoji popisi, novac i datumi idu s tobom i ostaju sigurni ako izgubiš ovaj mobitel.';

  @override
  String get guestDataTitle => 'Dodati unose s ovog mobitela?';

  @override
  String get guestDataBody =>
      'Ovaj račun već ima prostor. Možemo u njega dodati tvoje popise, novac i datume. Vidjet će ih svi u tom prostoru.';

  @override
  String guestDataMoneyStays(String currency) {
    return 'Tvoji troškovi i prihodi ne mogu se dodati jer taj prostor koristi $currency. Bit će izbrisani.';
  }

  @override
  String get guestDataBring => 'Dodaj ih';

  @override
  String get guestDataLeave => 'Izbriši ih';

  @override
  String get guestDataLeaveConfirmBody =>
      'Sve što je na ovom mobitelu uneseno prije prijave bit će izbrisano. Ovo se ne može poništiti.';

  @override
  String get settingsGuestTitle => 'Još nemaš račun';

  @override
  String get settingsGuestHint =>
      'Sve je samo na ovom mobitelu. Napravi račun da sve sačuvaš i podijeliš.';

  @override
  String get settingsGuestAccount => 'Napravi račun ili se prijavi';

  @override
  String get settingsGuestErase => 'Izbriši sve s ovog mobitela';

  @override
  String get settingsGuestEraseTitle => 'Izbrisati sve?';

  @override
  String get settingsGuestEraseBody =>
      'Tvoji popisi, novac i datumi izbrisat će se s ovog mobitela. Nigdje drugdje nema kopije.';

  @override
  String get settingsGuestEraseConfirm => 'Izbriši';

  @override
  String get bringDataTitle =>
      'Prenijeti svoje popise, novac i datume u zajednički prostor?';

  @override
  String get bringDataBody =>
      'Sve iz tvog osobnog prostora prelazi u zajednički i oboje to vidite. Ili počni ispočetka: tvoji popisi, novac i datumi ostaju sa strane i vraćaju se ako ikad prekinete vezu u aplikaciji.';

  @override
  String get bringDataBring => 'Prenesi';

  @override
  String get bringDataFresh => 'Počni ispočetka';

  @override
  String get settingsTitle => 'Postavke';

  @override
  String get settingsProfileSection => 'PROFIL';

  @override
  String get settingsPartnerSection => 'PARTNER';

  @override
  String get settingsInvitePartner => 'Pozovi partnera';

  @override
  String get settingsInvitePartnerHint => 'Podijeli kod da planirate zajedno';

  @override
  String get settingsPartnershipSection => 'POVEZANOST';

  @override
  String get settingsSpaceSection => 'TVOJ PROSTOR';

  @override
  String get settingsAccountSection => 'RAČUN';

  @override
  String get settingsAppearanceSection => 'IZGLED';

  @override
  String get settingsLegalSection => 'PRAVNO';

  @override
  String get settingsTerms => 'Uvjeti korištenja';

  @override
  String get settingsPrivacy => 'Politika privatnosti';

  @override
  String get settingsAnalytics => 'Dijeli anonimne podatke o korištenju';

  @override
  String get settingsAnalyticsHint =>
      'Pomaže nam vidjeti koje se značajke koriste. Bez oglasa, bez onoga što pišeš i bez ID-a uređaja.';

  @override
  String get settingsThemeSystem => 'Sustav';

  @override
  String get settingsThemeLight => 'Svijetla';

  @override
  String get settingsThemeDark => 'Tamna';

  @override
  String get settingsHaptics => 'Haptika';

  @override
  String get settingsPhoneCalendars => 'Kalendari na mobitelu';

  @override
  String get settingsPhoneCalendarsHint =>
      'Prikaži događaje iz kalendara na mobitelu uz vaše zajedničke. Ostaju na ovom mobitelu i nikad se ne dijele.';

  @override
  String get settingsPhoneCalendarsDenied =>
      'Oboje ne vidi tvoje kalendare. Možeš to dopustiti u postavkama mobitela kad god poželiš.';

  @override
  String get settingsPhoneCalendarsOpenSettings => 'Otvori postavke';

  @override
  String get settingsPhoneCalendarsPick => 'Kalendari za prikaz';

  @override
  String get settingsPhoneCalendarsNone => 'Na ovom mobitelu nema kalendara.';

  @override
  String get phoneExport => 'Dodaj događaje iz Oboje u moj kalendar';

  @override
  String get phoneExportHint =>
      'Tvoji se događaji pojavljuju u kalendaru na mobitelu i usklađuju u oba smjera.';

  @override
  String get phoneExportExplainerTitle =>
      'Tvoji događaji iz Oboje, u tvom kalendaru';

  @override
  String get phoneExportExplainerShared =>
      'Oboje dodaje vaše zajedničke događaje i tvoje „samo ja” događaje u kalendar na ovom mobitelu. Partnerovi „samo ja” događaji ostaju privatni.';

  @override
  String get phoneExportExplainerBothWays =>
      'Promijeni naslov, vrijeme ili mjesto ondje i Oboje to ažurira za vas dvoje. Obrišeš li događaj ondje, briše se i u Oboje, a imaš trenutak da to poništiš.';

  @override
  String get phoneExportExplainerOff =>
      'Isključi kad god želiš i Oboje će ukloniti svoje događaje iz tvog kalendara.';

  @override
  String get phoneExportContinue => 'Nastavi';

  @override
  String get phoneExportPickTitle => 'Odaberi kalendar';

  @override
  String get phoneExportNewCalendar => 'Novi kalendar „Oboje”';

  @override
  String get phoneExportNewCalendarHint =>
      'Drži događaje iz Oboje na jednom mjestu';

  @override
  String get phoneExportNewCalendarLocal => 'Samo na ovom mobitelu';

  @override
  String get phoneExportUseCalendar => 'Koristi ovaj kalendar';

  @override
  String get phoneExportCreateFailed =>
      'Ovaj mobitel nije mogao napraviti novi kalendar. Odaberi jedan od svojih.';

  @override
  String get phoneExportUnavailable =>
      'U taj kalendar ne mogu se dodavati događaji. Odaberi drugi.';

  @override
  String get phoneExportAccountLocal => 'Na ovom mobitelu';

  @override
  String get phoneExportAccountOther => 'Ostalo';

  @override
  String phoneExportStatus(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count događaja',
      few: '$count događaja',
      one: '$count događaj',
    );
    return 'Kalendar: $name · $_temp0';
  }

  @override
  String phoneExportSynced(String time) {
    return 'usklađeno $time';
  }

  @override
  String get phoneExportSyncing => 'Usklađivanje…';

  @override
  String get phoneExportSyncNow => 'Uskladi sada';

  @override
  String get phoneExportChangeHint => 'Odaberi drugi kalendar';

  @override
  String get phoneExportPausedMassDelete =>
      'Pauzirano: puno događaja iz Oboje odjednom je nestalo iz tvog kalendara. U Oboje ništa nije obrisano.';

  @override
  String get phoneExportPausedCalendarMissing =>
      'Pauzirano: kalendar koji je Oboje koristio više ne postoji. Odaberi drugi za nastavak.';

  @override
  String get phoneExportPausedPermission =>
      'Pauzirano: Oboje više ne može pristupiti tvom kalendaru.';

  @override
  String get phoneExportResume => 'Vrati ih';

  @override
  String get phoneExportChooseCalendar => 'Odaberi kalendar';

  @override
  String get phoneExportAllowAccess => 'Dopusti pristup';

  @override
  String get phoneExportPlusLapsed =>
      'Čeka se Plus. Tvoji događaji ostaju u kalendaru kakvi jesu.';

  @override
  String get phoneExportNeedsAccess =>
      'Oboje treba puni pristup tvojim kalendarima da bi dodavao događaje. Možeš ga dopustiti u postavkama mobitela.';

  @override
  String get phoneExportRemoved =>
      'Događaji iz Oboje uklonjeni su iz tvog kalendara.';

  @override
  String phoneExportDeletedInPhone(String title) {
    return '„$title” je obrisan u kalendaru na mobitelu';
  }

  @override
  String get phoneExportBannerTitle => 'Usklađivanje kalendara pauzirano';

  @override
  String get phoneExportBannerReview => 'Pogledaj';

  @override
  String get fromYourPhone => 'S tvog mobitela';

  @override
  String get deviceEventOpen => 'Otvori u Kalendaru';

  @override
  String get deviceEventNoTitle => '(Bez naslova)';

  @override
  String get deviceEventReadOnlyNote =>
      'Vidiš ga samo ti. Uredi ga u aplikaciji Kalendar.';

  @override
  String get settingsDisconnect => 'Prekini vezu';

  @override
  String settingsDisconnectConfirmTitle(String name) {
    return 'Prekinuti vezu: $name?';
  }

  @override
  String get settingsDisconnectConfirmBody =>
      'Vaši zajednički popisi, troškovi i događaji ostaju iza vas i više se neće prikazivati nikome od vas. Svatko od vas vraća se u svoj osobni prostor.';

  @override
  String get settingsCancel => 'Odustani';

  @override
  String settingsConnectedSince(String date) {
    return 'Povezani od $date';
  }

  @override
  String get settingsCurrencyLabel => 'Valuta';

  @override
  String get settingsSignOut => 'Odjava';

  @override
  String get settingsSignOutUnsyncedTitle =>
      'Odjava s nesinkroniziranim promjenama?';

  @override
  String settingsSignOutUnsyncedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count promjena nije sinkronizirano i izgubit će se ako se odjaviš.',
      few:
          '$count promjene nisu sinkronizirane i izgubit će se ako se odjaviš.',
      one:
          '$count promjena nije sinkronizirana i izgubit će se ako se odjaviš.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSignOutAnyway => 'Ipak se odjavi';

  @override
  String get settingsDeleteAccount => 'Izbriši račun';

  @override
  String get settingsDeleteAccountTitle => 'Izbrisati svoj račun?';

  @override
  String settingsDeleteAccountBody(String appName) {
    return 'Time se trajno brišu tvoj račun za $appName i tvoj profil te se odjavljuješ sa svih uređaja. Ovo se ne može poništiti.\n\nTvoj partner zadržava prostor koji ste dijelili, sa svim vašim popisima, novcem i datumima, kao svoj. Sve što je bilo samo tvoje briše se.\n\nPromjene koje još nisu sinkronizirane mogu se izgubiti.';
  }

  @override
  String settingsDeleteAccountBodySolo(String appName) {
    return 'Time se trajno brišu tvoj račun za $appName i tvoj profil te se odjavljuješ sa svih uređaja. Ovo se ne može poništiti.\n\nTvoji popisi, troškovi, događaji i privici brišu se u roku od 30 dana.\n\nPromjene koje još nisu sinkronizirane mogu se izgubiti.';
  }

  @override
  String settingsDeleteAccountTypeHint(String phrase) {
    return 'Upiši $phrase za potvrdu';
  }

  @override
  String get settingsDeleteAccountPhrase => 'IZBRIŠI';

  @override
  String get settingsDeleteAccountConfirm => 'Izbriši moj račun';

  @override
  String get settingsDeleteAccountOffline =>
      'Nisi na mreži. Poveži se s internetom da izbrišeš račun. Ništa nije izbrisano.';

  @override
  String get settingsDeleteAccountFailed =>
      'Nismo uspjeli izbrisati tvoj račun. Ništa nije izbrisano. Pokušaj ponovno.';

  @override
  String settingsVersion(String version) {
    return 'Oboje $version';
  }

  @override
  String get description => 'Opis';

  @override
  String get descriptionHint => 'Dodaj bilješke, veličinu, boju…';

  @override
  String get link => 'Poveznica';

  @override
  String get linkHint => 'Zalijepi poveznicu';

  @override
  String get copied => 'Kopirano';

  @override
  String get dueDate => 'Rok';

  @override
  String get noDueDate => 'Bez roka';

  @override
  String get estimatedCost => 'Procijenjena cijena';

  @override
  String get assignedTo => 'Zaduženo';

  @override
  String get assigneeMe => 'Ti';

  @override
  String get assigneePartner => 'Partner';

  @override
  String get formerPartner => 'Prijašnji partner';

  @override
  String get assigneeNobody => 'Nitko';

  @override
  String get markPurchased => 'Označi kao kupljeno';

  @override
  String get purchased => 'Kupljeno';

  @override
  String get undoPurchase => 'Poništi';

  @override
  String get purchasedSnack => 'Dodano u tvoje kupnje';

  @override
  String get addExpense => 'Dodaj trošak';

  @override
  String get save => 'Spremi';

  @override
  String get quickAddItemTitle => 'Dodaj stavku';

  @override
  String get add => 'Dodaj';

  @override
  String get comingSoon => 'Uskoro';

  @override
  String get createListFirst => 'Prvo napravi popis';

  @override
  String itemAddedTo(String list) {
    return 'Dodano u: $list';
  }

  @override
  String get addTransactionTitle => 'Dodaj transakciju';

  @override
  String get addIncome => 'Dodaj prihod';

  @override
  String get addToFund => 'Dodaj u fond';

  @override
  String get withdrawFromFund => 'Podigni';

  @override
  String get saveChanges => 'Spremi promjene';

  @override
  String get closeLabel => 'Zatvori';

  @override
  String get deleteTransactionAction => 'Izbriši transakciju';

  @override
  String get deleteTransactionConfirmTitle => 'Izbrisati ovu transakciju?';

  @override
  String get deleteTransactionConfirmBody => 'Bit će uklonjena kod vas oboje.';

  @override
  String get discardExpenseTitle => 'Odbaciti ovaj trošak?';

  @override
  String get discardEntryTitle => 'Odbaciti ovaj unos?';

  @override
  String get discardEventTitle => 'Odbaciti ovaj događaj?';

  @override
  String get discardEntryBody => 'Sve što si unio bit će izgubljeno.';

  @override
  String get discardAction => 'Odbaci';

  @override
  String get keepEditingAction => 'Nastavi uređivati';

  @override
  String get numpadDecimal => 'Decimalni separator';

  @override
  String get titleFieldHint => 'Za što?';

  @override
  String chipPaidBy(String name) {
    return 'Plaćeno: $name';
  }

  @override
  String get chipPaidByYou => 'Plaćeno: ti';

  @override
  String get paidByYou => 'plaćeno: ti';

  @override
  String get chipDateYesterday => 'Jučer';

  @override
  String get chipDatePick => 'Odaberi datum';

  @override
  String get chipDone => 'Gotovo';

  @override
  String get chipPaidByTitle => 'Tko je platio';

  @override
  String get chipDateTitle => 'Datum';

  @override
  String get chipCategoryTitle => 'Kategorija';

  @override
  String get chipFundTitle => 'Fond';

  @override
  String amountSemanticsEmpty(String currency) {
    return 'Iznos, nula $currency';
  }

  @override
  String amountSemanticsWhole(int whole, String currency) {
    return 'Iznos, $whole $currency';
  }

  @override
  String amountSemanticsFraction(
    int whole,
    String currency,
    int fraction,
    String unit,
  ) {
    return 'Iznos, $whole $currency i $fraction $unit';
  }

  @override
  String get fractionUnitCents => 'centi';

  @override
  String get fractionUnitThousandths => 'tisućinki';

  @override
  String get typeExpense => 'Trošak';

  @override
  String get typeIncome => 'Prihod';

  @override
  String get typeFund => 'Fond';

  @override
  String get payerMe => 'Ti';

  @override
  String get payerShared => 'Zajedno';

  @override
  String get today => 'Danas';

  @override
  String get note => 'Bilješka';

  @override
  String get noteHint => 'Dodaj bilješku';

  @override
  String get receipt => 'Račun';

  @override
  String get addReceipt => 'Dodaj račun';

  @override
  String get hasReceipt => 'Ima račun';

  @override
  String get chooseCategory => 'Odaberi kategoriju';

  @override
  String get chooseFund => 'Odaberi fond';

  @override
  String get transactionSaved => 'Transakcija je spremljena';

  @override
  String get editTransactionTitle => 'Uredi transakciju';

  @override
  String get transactionDeleted => 'Transakcija je izbrisana';

  @override
  String get financeTitle => 'Novac';

  @override
  String monthSpend(String month) {
    return 'POTROŠNJA, $month';
  }

  @override
  String get segmentTransactions => 'Transakcije';

  @override
  String get segmentFunds => 'Fondovi';

  @override
  String get filterAll => 'Sve';

  @override
  String get todayLabel => 'DANAS';

  @override
  String get yesterdayLabel => 'JUČER';

  @override
  String paidBy(String name) {
    return 'plaćeno: $name';
  }

  @override
  String get newFund => 'Novi fond';

  @override
  String get editFund => 'Uredi fond';

  @override
  String get deleteFund => 'Izbriši fond';

  @override
  String get fundNotEmpty =>
      'Podigni cijelo stanje na nulu prije brisanja ovog fonda.';

  @override
  String get fundInUse => 'Ovaj fond koristi pravilo ponavljanja';

  @override
  String get insufficientFunds => 'U ovom fondu nema dovoljno sredstava.';

  @override
  String availableBalance(String amount) {
    return 'Dostupno: $amount';
  }

  @override
  String get fundName => 'Naziv fonda';

  @override
  String get fundTarget => 'Ciljani iznos';

  @override
  String get fundDeadlineLabel => 'Rok';

  @override
  String get fundGoalTitle => 'Cilj';

  @override
  String get fundGoalOptional => 'Neobavezno';

  @override
  String get fundIconTitle => 'Ikona';

  @override
  String get fundByTitle => 'Do';

  @override
  String get fundClear => 'Očisti';

  @override
  String fundSaveMonthly(String amount, String month) {
    return 'Štedi $amount mjesečno da ga ostvariš do $month';
  }

  @override
  String get fundDatePassed => 'Ciljani datum je prošao';

  @override
  String fundDeadline(String date) {
    return 'do $date';
  }

  @override
  String fundOf(String current, String target) {
    return '$current od $target';
  }

  @override
  String get goalReached => 'Cilj je ostvaren';

  @override
  String toGo(String amount) {
    return 'još $amount';
  }

  @override
  String get fundBalanceLabel => 'STANJE';

  @override
  String get deposit => 'Uplati';

  @override
  String get withdraw => 'Podigni';

  @override
  String get history => 'Povijest';

  @override
  String get emptyFundsTitle => 'Još nema fondova';

  @override
  String get emptyFundsBody =>
      'Napravi jedan i počnite zajedno štedjeti za nešto.';

  @override
  String get emptyFundsBodySolo => 'Napravi jedan i počni štedjeti za nešto.';

  @override
  String get recurringTitle => 'Ponavljajuće';

  @override
  String get newRecurring => 'Novo ponavljanje';

  @override
  String get editRecurring => 'Uredi ponavljanje';

  @override
  String get frequencyWeekly => 'Tjedno';

  @override
  String get frequencyMonthly => 'Mjesečno';

  @override
  String get frequencyYearly => 'Godišnje';

  @override
  String nextRun(String date) {
    return 'sljedeće: $date';
  }

  @override
  String get firstRun => 'Prvo izvršenje';

  @override
  String get ruleDeleted => 'Pravilo je izbrisano';

  @override
  String get emptyRecurringTitle => 'Još nema pravila ponavljanja';

  @override
  String get emptyRecurringBody =>
      'Postavi ih za račune i prijenose koji se ponavljaju svaki tjedan, mjesec ili godinu.';

  @override
  String get recurringSubscription => 'Pretplata';

  @override
  String get recurringSubscriptionHint => 'Streaming, aplikacije, članarine';

  @override
  String get recurringSectionSubscriptions => 'Pretplate';

  @override
  String get recurringSectionBills => 'Računi';

  @override
  String get recurringSectionIncome => 'Prihodi i štednja';

  @override
  String get recurringEveryMonth => 'Svaki mjesec odlazi';

  @override
  String recurringPerMonth(String amount) {
    return '$amount mjesečno';
  }

  @override
  String recurringPerYear(String amount) {
    return '$amount godišnje';
  }

  @override
  String recurringSubscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pretplata',
      few: '$count pretplate',
      one: '$count pretplata',
    );
    return '$_temp0';
  }

  @override
  String get recurringDueToday => 'danas';

  @override
  String get recurringDueTomorrow => 'sutra';

  @override
  String recurringDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'za $count dana',
      few: 'za $count dana',
      one: 'za $count dan',
    );
    return '$_temp0';
  }

  @override
  String get recurringPaused => 'Pauzirano';

  @override
  String recurringEntryActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktivnih',
      few: '$count aktivna',
      one: '$count aktivno',
    );
    return '$_temp0';
  }

  @override
  String get recurringEntryEmpty => 'Dodaj stanarinu, pretplate…';

  @override
  String get categoriesTitle => 'Kategorije';

  @override
  String get categoryName => 'Naziv kategorije';

  @override
  String get newCategory => 'Nova kategorija';

  @override
  String get renameCategory => 'Preimenuj kategoriju';

  @override
  String get categoryInUse =>
      'Ovu kategoriju koristi neka transakcija pa se ne može izbrisati.';

  @override
  String get categoryDeleted => 'Kategorija je izbrisana';

  @override
  String get kindExpense => 'Trošak';

  @override
  String get kindIncome => 'Prihod';

  @override
  String get cancel => 'Odustani';

  @override
  String get calendarTitle => 'Kalendar';

  @override
  String get todayGroup => 'DANAS';

  @override
  String get thisWeekGroup => 'OVAJ TJEDAN';

  @override
  String get laterGroup => 'KASNIJE';

  @override
  String get earlier => 'Ranije';

  @override
  String get allDay => 'Cijeli dan';

  @override
  String get newEvent => 'Novi događaj';

  @override
  String get editEvent => 'Uredi događaj';

  @override
  String get eventTitleHint => 'Naziv događaja';

  @override
  String get location => 'Lokacija';

  @override
  String get locationHint => 'Lokacija';

  @override
  String get reminder => 'Podsjetnik';

  @override
  String get reminderNone => 'Nema';

  @override
  String get reminder15m => '15 min';

  @override
  String get reminder1h => '1 sat';

  @override
  String get reminder1d => '1 dan';

  @override
  String get reminder1w => '1 tjedan';

  @override
  String get noReminder => 'Bez podsjetnika';

  @override
  String remindBefore(String label) {
    return 'Podsjeti $label prije';
  }

  @override
  String reminderBody(String label, String time) {
    return 'za $label · $time';
  }

  @override
  String get pinCountdown => 'Istakni odbrojavanje na početnoj';

  @override
  String get showCountdownOnHome => 'Prikaži odbrojavanje na početnoj';

  @override
  String get deleteEvent => 'Izbriši događaj';

  @override
  String deleteEventConfirm(String title) {
    return 'Izbrisati „$title”? Ovo se ne može poništiti.';
  }

  @override
  String get eventDeleted => 'Događaj je izbrisan';

  @override
  String deleteRepeatingEventConfirm(String title) {
    return 'Izbrisati „$title” i sva njegova ponavljanja? Za sada nema iznimki za pojedinačna ponavljanja, pa se briše cijela serija. Ovo se ne može poništiti.';
  }

  @override
  String get eventEnds => 'Završava';

  @override
  String get eventEndDate => 'Datum završetka';

  @override
  String get eventEndTime => 'Vrijeme završetka';

  @override
  String get eventEndError => 'Kraj mora biti nakon početka.';

  @override
  String get repeat => 'Ponavljanje';

  @override
  String get repeatNever => 'Nikad';

  @override
  String get repeatDaily => 'Dnevno';

  @override
  String get repeatWeekly => 'Tjedno';

  @override
  String get repeatEveryTwoWeeks => 'Svaka 2 tjedna';

  @override
  String get repeatMonthly => 'Mjesečno';

  @override
  String get repeatYearly => 'Godišnje';

  @override
  String get repeatUntil => 'Do';

  @override
  String get repeatUntilDate => 'Do datuma';

  @override
  String get repeatUntilError => 'Datum završetka je prije prvog događaja.';

  @override
  String get repeatSeriesNote => 'Promjene vrijede za cijelu seriju.';

  @override
  String repeatsUntil(String rule, String date) {
    return '$rule do $date';
  }

  @override
  String get eventWhatsHappening => 'Što se događa?';

  @override
  String get addEvent => 'Dodaj događaj';

  @override
  String get eventChipDate => 'Datum';

  @override
  String get eventChipTime => 'Vrijeme';

  @override
  String get eventChipMore => 'Više';

  @override
  String get eventMoreTitle => 'Više';

  @override
  String get eventPinned => 'Istaknuto';

  @override
  String get eventAudienceTogether => 'Zajedno';

  @override
  String get eventAudienceJustMe => 'Samo ja';

  @override
  String get eventPersonalYou => 'Samo ti';

  @override
  String eventPersonalPartner(String name) {
    return 'Samo $name';
  }

  @override
  String get tomorrow => 'Sutra';

  @override
  String get thisWeekend => 'Ovaj vikend';

  @override
  String get nextWeek => 'Sljedeći tjedan';

  @override
  String get eventStarts => 'Počinje';

  @override
  String get eventLastDay => 'Zadnji dan';

  @override
  String get durationHalfHour => '30 min';

  @override
  String get durationOneHour => '1 sat';

  @override
  String get durationTwoHours => '2 sata';

  @override
  String get durationEvening => 'Cijelu večer';

  @override
  String get durationNoEnd => 'Bez kraja';

  @override
  String get repeatEveryDay => 'Svaki dan';

  @override
  String get repeatEveryWeek => 'Svaki tjedan';

  @override
  String get repeatEveryTwoWeeksPhrase => 'Svaka 2 tjedna';

  @override
  String get repeatEveryMonth => 'Svaki mjesec';

  @override
  String get repeatEveryYear => 'Svake godine';

  @override
  String eventSummaryRepeat(String rule, String when) {
    return '$rule · od $when';
  }

  @override
  String eventSummaryUntil(String summary, String date) {
    return '$summary · do $date';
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
    return 'Kada: $summary. Dodirni za promjenu datuma.';
  }

  @override
  String reminderChipValue(String label) {
    return '$label prije';
  }

  @override
  String get calendarWeek => 'Tjedan';

  @override
  String get calendarMonth => 'Mjesec';

  @override
  String get calendarToday => 'Danas';

  @override
  String get calendarNothingThisDay => 'Ovaj dan nema ničeg planiranog';

  @override
  String calendarDayLabel(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count događaja',
      few: '$count događaja',
      one: '$count događaj',
      zero: 'nema događaja',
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
      other: '$days dana',
      few: '$days dana',
      one: '$days dan',
      zero: 'Danas',
    );
    return 'ISTAKNUTO · $_temp0';
  }

  @override
  String get seeAll => 'Prikaži sve';

  @override
  String get homeActiveLists => 'Aktivni popisi';

  @override
  String get homeUpcoming => 'Nadolazeće';

  @override
  String get homeRecentActivity => 'Nedavna aktivnost';

  @override
  String homeSpentTogether(String month) {
    return 'Zajednički troškovi · $month';
  }

  @override
  String homeSpent(String month) {
    return 'Troškovi · $month';
  }

  @override
  String get homeInviteTitle => 'Napravljeno za dvoje';

  @override
  String get homeInviteBody =>
      'Pozovi partnera i podijelite sve što je ovdje dodano.';

  @override
  String get homeInviteAction => 'Pozovi';

  @override
  String get homeInviteDismiss => 'Zatvori';

  @override
  String homeExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count troškova',
      few: '$count troška',
      one: '$count trošak',
    );
    return '$_temp0';
  }

  @override
  String activityAddedItem(String name, String item, String list) {
    return '$name: dodano $item u popis $list';
  }

  @override
  String activityAddedItems(String name, int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stavki',
      few: '$count stavke',
      one: '$count stavka',
    );
    return '$name: dodano $_temp0 u popis $list';
  }

  @override
  String activityCheckedItem(String name, String item, String list) {
    return '$name: označeno $item u popisu $list';
  }

  @override
  String activityCheckedItems(String name, int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stavki',
      few: '$count stavke',
      one: '$count stavka',
    );
    return '$name: označeno $_temp0 u popisu $list';
  }

  @override
  String checkedByCaption(String name) {
    return 'označeno: $name';
  }

  @override
  String activityLoggedExpense(String name, String amount) {
    return '$name: unesen trošak $amount';
  }

  @override
  String activityLoggedExpenseIn(String name, String amount, String category) {
    return '$name: unesen trošak $amount · $category';
  }

  @override
  String activityAddedEvent(String name, String title, String date) {
    return '$name: dodan događaj $title · $date';
  }

  @override
  String partnerActive(String name, String ago) {
    return '$name · aktivnost $ago';
  }

  @override
  String partnerJoined(String name) {
    return '$name je tu';
  }

  @override
  String get partnerJoinedGeneric => 'Tvoj partner je tu';

  @override
  String partnerDeletedAccount(String name) {
    return 'Račun osobe $name je izbrisan. Tvoji popisi, novac i datumi i dalje su ovdje.';
  }

  @override
  String get partnerDeletedAccountGeneric =>
      'Račun tvog partnera je izbrisan. Tvoji popisi, novac i datumi i dalje su ovdje.';

  @override
  String get pinHintTitle => 'Istakni događaj';

  @override
  String get pinHintBody =>
      'Istakni datum u Kalendaru i ovdje će se prikazati kao odbrojavanje.';

  @override
  String get openCalendar => 'Otvori Kalendar';

  @override
  String get relativeJustNow => 'upravo sada';

  @override
  String relativeMinutesAgo(int count) {
    return 'prije $count min';
  }

  @override
  String relativeHoursAgo(int count) {
    return 'prije $count h';
  }

  @override
  String get relativeYesterday => 'jučer';

  @override
  String relativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'prije $count dana',
      one: 'prije $count dan',
    );
    return '$_temp0';
  }

  @override
  String get splashOffline =>
      'Ne možemo doći do poslužitelja. Pokušavamo ponovno…';

  @override
  String get splashRetry => 'Pokušaj ponovno';

  @override
  String countdownDaysShort(int days) {
    return '$days d';
  }

  @override
  String get countdownTomorrow => 'Sutra';

  @override
  String get pinnedLabel => 'Istaknuto';

  @override
  String get syncDone => 'Sinkronizirano';

  @override
  String get budget => 'Budžet';

  @override
  String get budgetOptional => 'Budžet (neobavezno)';

  @override
  String get budgetNone => 'Bez budžeta';

  @override
  String get budgetSet => 'Postavi budžet';

  @override
  String get budgetEdit => 'Uredi budžet';

  @override
  String get budgetRemove => 'Ukloni budžet';

  @override
  String get budgetSpentSoFar => 'Potrošeno do sada';

  @override
  String budgetOf(String spent, String budget) {
    return '$spent od $budget';
  }

  @override
  String budgetRemaining(String amount) {
    return 'preostalo: $amount';
  }

  @override
  String budgetOverBy(String amount) {
    return 'iznad budžeta za $amount';
  }

  @override
  String budgetSemantics(
    String budget,
    String spent,
    String planned,
    String status,
  ) {
    return 'Budžet $budget. Potrošeno $spent, planirano $planned. $status';
  }

  @override
  String get delete => 'Izbriši';

  @override
  String get doneAction => 'Gotovo';

  @override
  String get swipeDeleteHint => 'Povuci ulijevo za brisanje';

  @override
  String get deleteItemConfirmTitle => 'Izbrisati ovu stavku?';

  @override
  String get deleteItemConfirmBody => 'Bit će uklonjena kod vas oboje.';

  @override
  String get deleteConfirmBodySolo => 'Bit će uklonjeno.';

  @override
  String get itemSaved => 'Spremljeno';

  @override
  String get itemTitleHint => 'Stavka';

  @override
  String get itemNotesHint => 'Dodaj bilješke';

  @override
  String get chipPrice => 'Cijena';

  @override
  String get chipPriceRemove => 'Ukloni cijenu';

  @override
  String get chipAssignee => 'Zaduženo';

  @override
  String get chipLink => 'Poveznica';

  @override
  String get dueTomorrow => 'Sutra';

  @override
  String get dueThisWeekend => 'Ovaj vikend';

  @override
  String get dueNextWeek => 'Sljedeći tjedan';

  @override
  String get dueCalendar => 'Odaberi datum';

  @override
  String get dueDateTitle => 'Rok';

  @override
  String get assigneeTitle => 'Zaduženo';

  @override
  String get linkTitle => 'Poveznica';

  @override
  String get settingsLanguageSection => 'JEZIK';

  @override
  String get settingsLanguageSystem => 'Jezik uređaja';

  @override
  String get onboardingTitle => 'Uredimo vaš zajednički prostor';

  @override
  String get onboardingShoppingList => 'Započni popis za kupovinu';

  @override
  String get onboardingExpense => 'Upiši zajednički trošak';

  @override
  String get onboardingExpenseSolo => 'Upiši trošak';

  @override
  String get onboardingEvent => 'Dodaj datum za pamćenje';

  @override
  String get onboardingSkip => 'Preskoči zasad';

  @override
  String get onboardingShoppingListName => 'Kupovina';

  @override
  String settingsCurrencyChangeTitle(String code) {
    return 'Promijeniti valutu u $code?';
  }

  @override
  String settingsCurrencyChangeBody(String name) {
    return 'Oboje ćete vidjeti iznose u valuti $name. Postojeći iznosi neće se pretvoriti.';
  }

  @override
  String settingsCurrencyChangeBodySolo(String name) {
    return 'Iznosi će se prikazivati u valuti $name. Postojeći iznosi neće se pretvoriti.';
  }

  @override
  String get settingsCurrencyChangeConfirm => 'Promijeni';

  @override
  String get settingsCurrencyOffline =>
      'Nisi na mreži. Poveži se s internetom da promijeniš valutu.';

  @override
  String get oftenAdded => 'Često dodaješ';

  @override
  String get startShopping => 'Kreni u kupnju';

  @override
  String shoppingProgress(int done, int total) {
    return '$done od $total';
  }

  @override
  String get shoppingInCart => 'U košarici';

  @override
  String get shoppingAllDone => 'Sve gotovo';

  @override
  String get shoppingAllDoneBody => 'Sve je u košarici.';

  @override
  String get shoppingFinish => 'Završi';

  @override
  String get logAsExpense => 'Zabilježi kao trošak';

  @override
  String listExpenseNote(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stavki',
      few: '$count stavke',
      one: '$count stavka',
    );
    return '$name · $_temp0';
  }

  @override
  String get expenseLogged => 'Trošak je zabilježen';

  @override
  String get clearTickedItems => 'Očisti označeno';

  @override
  String itemsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uklonjeno $count stavki',
      few: 'Uklonjene $count stavke',
      one: 'Uklonjena $count stavka',
    );
    return '$_temp0';
  }

  @override
  String get shoppingEmpty => 'Nema se što kupiti';

  @override
  String get overviewEntryTitle => 'Pregled potrošnje';

  @override
  String get overviewEntrySubtitle => 'Po kategorijama i tko je platio';

  @override
  String get overviewTitle => 'Potrošnja';

  @override
  String get overviewTotalCaption => 'UKUPNO POTROŠENO';

  @override
  String get overviewFirstMonth => 'Prvi mjesec';

  @override
  String overviewLess(String amount, String month) {
    String _temp0 = intl.Intl.selectLogic(month, {'other': ''});
    return '$amount manje nego prošli mjesec$_temp0';
  }

  @override
  String overviewMore(String amount, String month) {
    String _temp0 = intl.Intl.selectLogic(month, {'other': ''});
    return '$amount više nego prošli mjesec$_temp0';
  }

  @override
  String overviewSame(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {'other': ''});
    return 'Isto kao prošli mjesec$_temp0';
  }

  @override
  String get overviewByCategory => 'Po kategorijama';

  @override
  String get overviewUncategorized => 'Bez kategorije';

  @override
  String get overviewWhoPaid => 'Tko je platio';

  @override
  String overviewYouPaid(String amount) {
    return 'Ti: $amount';
  }

  @override
  String overviewPartnerPaid(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String overviewSharedPaid(String amount) {
    return 'Zajedno $amount';
  }

  @override
  String get overviewDaily => 'Dnevni ritam';

  @override
  String overviewEmptyTitle(String month) {
    return 'Nema potrošnje: $month';
  }

  @override
  String get overviewEmptyBody => 'Dodaj trošak i pojavit će se ovdje.';

  @override
  String get overviewPrevMonth => 'Prethodni mjesec';

  @override
  String get overviewNextMonth => 'Sljedeći mjesec';

  @override
  String overviewCategorySemantics(String name, int percent) {
    return '$name $percent posto';
  }

  @override
  String overviewChartSemantics(String summary) {
    return 'Potrošnja po kategorijama: $summary';
  }

  @override
  String overviewDailySemantics(int day) {
    return 'Dnevna potrošnja, najviše $day. dan u mjesecu';
  }

  @override
  String get shortcutAddToList => 'Dodaj na popis';

  @override
  String get shortcutLogExpense => 'Zabilježi trošak';

  @override
  String get shortcutAddEvent => 'Dodaj događaj';

  @override
  String get shortcutStartShopping => 'Kreni u kupnju';

  @override
  String deepLinkItemAdded(String item, String list) {
    return 'Dodano: $item u $list';
  }

  @override
  String get widgetWhenToday => 'Danas';

  @override
  String get widgetWhenTomorrow => 'Sutra';

  @override
  String widgetWhenInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Za $count dana',
      one: 'Za $count dan',
    );
    return '$_temp0';
  }

  @override
  String get widgetNoUpcoming => 'Nema nadolazećih datuma';

  @override
  String get widgetNoUpcomingHint => 'Planirajte nešto zajedno.';

  @override
  String get widgetNoUpcomingHintSolo => 'Dodaj datum da ga vidiš ovdje.';

  @override
  String get widgetNotPaired => 'Još niste povezani';

  @override
  String get widgetNoLists => 'Još nema popisa';

  @override
  String get widgetListDone => 'Ništa više za kupiti';

  @override
  String widgetMore(int count) {
    return '+$count još';
  }

  @override
  String pushPrimerTitle(String name) {
    return 'Želiš li dobiti obavijest kad $name nešto doda?';
  }

  @override
  String get pushPrimerTitleNoName =>
      'Želiš li dobiti obavijest kad tvoj partner nešto doda?';

  @override
  String get pushPrimerBody =>
      'Javit ćemo ti za zajedničke popise, troškove i planove. Ti biraš što, a možeš postaviti i sate mira.';

  @override
  String get pushPrimerAccept => 'Uključi';

  @override
  String get pushPrimerDecline => 'Ne sada';

  @override
  String get pushToastOpen => 'Otvori';

  @override
  String get settingsNotificationsSection => 'OBAVIJESTI';

  @override
  String get notifEnabled => 'Obavijesti';

  @override
  String get notifLists => 'Promjene popisa';

  @override
  String get notifExpenses => 'Troškovi';

  @override
  String get notifCalendar => 'Kalendar';

  @override
  String get notifQuietHours => 'Sati mira';

  @override
  String get notifQuietFrom => 'Od';

  @override
  String get notifQuietTo => 'Do';

  @override
  String get notifQuietHint => 'Bez obavijesti između ovih sati.';

  @override
  String get notifSystemOff =>
      'Obavijesti su za Oboje isključene u postavkama tvog telefona. Možeš ih tamo uključiti kad god želiš.';

  @override
  String get plusHeroSubtitle => 'za vas oboje';

  @override
  String get plusHeroSubtitleSolo => 'za tebe, i za partnera kad se pridruži';

  @override
  String get plusBadge => 'Plus';

  @override
  String get plusBenefitsTitle => 'Što dobivaš';

  @override
  String get plusBenefitPhotos => 'Fotografije uz stavke i računi';

  @override
  String get plusBenefitBudgets => 'Budžeti za popise i kategorije';

  @override
  String get plusBenefitOverview => 'Pregled potrošnje, trendovi i izvoz u CSV';

  @override
  String get plusBenefitGoals => 'Više od jednog cilja štednje';

  @override
  String get plusBenefitWidgets => 'Widgeti na početnom zaslonu';

  @override
  String get plusBenefitPhoneCalendars =>
      'Dvosmjerna sinkronizacija s kalendarom na mobitelu';

  @override
  String get plusBenefitAppIcons => 'Alternativne ikone aplikacije';

  @override
  String get plusPlanYearly => 'Godišnje';

  @override
  String get plusPlanMonthly => 'Mjesečno';

  @override
  String get plusSavePercent => 'Uštedi 37%';

  @override
  String plusPricePerYear(String price) {
    return '$price/godišnje';
  }

  @override
  String plusPricePerMonth(String price) {
    return '$price/mjesečno';
  }

  @override
  String get plusPlaceholderYearlyPrice => '29,99 €';

  @override
  String get plusPlaceholderMonthlyPrice => '3,99 €';

  @override
  String get plusStartTrial => 'Započni 7 dana besplatno';

  @override
  String get plusComingSoon => 'Uskoro';

  @override
  String get plusRestore => 'Vrati kupnje';

  @override
  String get plusSmallPrint =>
      'Pretplata se automatski obnavlja dok je ne otkažeš. Možeš je otkazati bilo kada u postavkama App Storea ili Google Playa.';

  @override
  String get plusTerms => 'Uvjeti';

  @override
  String get plusPrivacy => 'Privatnost';

  @override
  String get plusReassurance => 'Jedna pretplata pokriva oboje partnera';

  @override
  String get plusReassuranceSolo =>
      'Kad se partner pridruži, Plus vrijedi za oboje';

  @override
  String get plusNoticeUnavailable => 'Kupnje još nisu dostupne.';

  @override
  String get plusNoticeRestored => 'Kupnje su vraćene.';

  @override
  String get plusNoticeNothingToRestore => 'Nema što vratiti.';

  @override
  String get plusNoticeFailed => 'Nešto je pošlo po zlu. Pokušaj ponovno.';

  @override
  String get plusSubscribe => 'Pretplati se';

  @override
  String get plusNoticeNetwork =>
      'Nema veze. Provjeri internet i pokušaj ponovno.';

  @override
  String get plusNoticeNotAllowed =>
      'Kupnje nisu dopuštene na ovom uređaju ili računu.';

  @override
  String get plusNoticePending => 'Tvoja kupnja čeka odobrenje.';

  @override
  String plusSettingsActiveUntil(String date) {
    return 'Aktivno do $date';
  }

  @override
  String get plusSettingsFree => 'Besplatno';

  @override
  String get plusGoalLockedHint => 'Drugi cilj štednje dio je Oboje Plusa';

  @override
  String get widgetLocked => 'Otključaj uz Oboje Plus';

  @override
  String get monthlyBudgetTitle => 'Budžet za ovaj mjesec';

  @override
  String get monthlyBudgetEmptyPrompt => 'Postavi mjesečni limit';

  @override
  String get monthlyBudgetSheetTitle => 'Mjesečni limit';

  @override
  String get monthlyBudgetRemove => 'Ukloni limit';

  @override
  String monthlyBudgetOfLimit(String limit) {
    return 'od $limit';
  }

  @override
  String monthlyBudgetLeft(String amount) {
    return 'još $amount';
  }

  @override
  String monthlyBudgetOver(String amount) {
    return '$amount previše';
  }

  @override
  String monthlyBudgetDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Još $count dana',
      few: 'Još $count dana',
      one: 'Još $count dan',
    );
    return '$_temp0';
  }

  @override
  String monthlyBudgetPerDay(String amount) {
    return '≈ $amount dnevno';
  }

  @override
  String monthlyBudgetLeftThisMonth(String amount) {
    return 'Još $amount ovaj mjesec';
  }

  @override
  String monthlyBudgetLeftAfterThis(String amount) {
    return 'Još $amount nakon ovoga';
  }

  @override
  String monthlyBudgetOverTheLimit(String amount) {
    return '$amount preko limita';
  }

  @override
  String get monthlyBudgetOffline =>
      'Nisi na mreži. Poveži se s internetom da promijeniš mjesečni limit.';

  @override
  String monthlyBudgetSemantics(String spent, String limit, String status) {
    return 'Budžet za ovaj mjesec: potrošeno $spent od $limit, $status';
  }

  @override
  String get settingsAboutSection => 'O APLIKACIJI';

  @override
  String get whatsNewTitle => 'Što je novo';

  @override
  String whatsNewSheetTitle(String version) {
    return 'Što je novo u $version';
  }

  @override
  String get whatsNewGotIt => 'U redu';

  @override
  String whatsNewVersionLabel(String version) {
    return 'Verzija $version';
  }

  @override
  String get whatsNew110CalendarSyncTitle =>
      'Sinkronizacija s kalendarom na mobitelu';

  @override
  String get whatsNew110CalendarSyncBody =>
      'Zajednički događaji idu u kalendar koji odabereš, a promjene koje ondje napraviš vraćaju se u Oboje.';

  @override
  String get whatsNew110MoneyToolsTitle => 'Pametniji novac';

  @override
  String get whatsNew110MoneyToolsBody =>
      'Budžeti po kategoriji s upozorenjem na 80 % i 100 %, trendovi kroz mjesece i izvoz u CSV.';

  @override
  String get whatsNew110ReceiptArchiveTitle => 'Arhiva računa';

  @override
  String get whatsNew110ReceiptArchiveBody =>
      'Svi računi na jednom mjestu, uz rok garancije i podsjetnik mjesec dana prije isteka.';

  @override
  String get whatsNew110BudgetTitle => 'Mjesečni limit potrošnje';

  @override
  String get whatsNew110BudgetBody =>
      'Postavi mjesečni limit u Novcu i odmah vidi koliko je ostalo dok dodaješ troškove.';

  @override
  String get whatsNew110ReceiptTitle => 'Skeniraj račune';

  @override
  String get whatsNew110ReceiptBody =>
      'Fotografiraj račun pa ćemo ispuniti iznos i datum, a slika ostaje uz trošak.';

  @override
  String get whatsNew110ScanListTitle => 'Skeniraj popis za kupovinu';

  @override
  String get whatsNew110ScanListBody =>
      'Fotografiraj rukom pisani popis i njegove će se stavke dodati u tvoj popis.';

  @override
  String get whatsNew110CalendarWidgetsTitle => 'Widgeti za kalendar';

  @override
  String get whatsNew110CalendarWidgetsBody =>
      'Sljedeći datum na malom widgetu ili nadolazeći tjedan na većem.';

  @override
  String get whatsNew110WeeklyCheckInTitle => 'Tjedni pregled';

  @override
  String get whatsNew110WeeklyCheckInBody =>
      'Kratak pogled na vaš zajednički tjedan, svake nedjelje.';

  @override
  String get whatsNew110MomentsTitle => 'Male zahvale i mjesečni sažetak';

  @override
  String get whatsNew110MomentsBody =>
      'Pošalji brzu zahvalu i pogledaj u mjesečnom sažetku što ste zajedno obavili.';

  @override
  String get whatsNew110CalendarFixesTitle => 'Popravci kalendara';

  @override
  String get whatsNew110CalendarFixesBody =>
      'Događaji čuvaju datum koji odabereš, a odbrojavanja su točna.';

  @override
  String get widgetNothingPlanned => 'Ništa nije planirano';

  @override
  String get widgetAddDateHint => 'Dodaj datum';

  @override
  String get thanksAction => 'Hvala';

  @override
  String get thanksDone => 'Zahvaljeno';

  @override
  String activityThankedYou(String name, String what) {
    return '$name: zahvala za „$what”';
  }

  @override
  String activityThankedYouPlain(String name) {
    return '$name ti zahvaljuje';
  }

  @override
  String get notifThanks => 'Zahvale';

  @override
  String recapTitleTogether(String month) {
    return 'Vaš $month zajedno';
  }

  @override
  String recapTitleSolo(String month) {
    return 'Tvoj $month';
  }

  @override
  String get recapCardSubtitle => 'Pogledajte kako je prošlo';

  @override
  String get recapCardSubtitleSolo => 'Pogledaj kako je prošlo';

  @override
  String get recapDismiss => 'Sakrij pregled';

  @override
  String get recapIntroBody => 'Evo što ste vas dvoje obavili.';

  @override
  String get recapIntroBodySolo => 'Pogled unatrag samo za tebe.';

  @override
  String recapDatesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'termina u kalendaru',
      one: 'termin u kalendaru',
    );
    return '$_temp0';
  }

  @override
  String recapTickedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'označenih stavki',
      few: 'označene stavke',
      one: 'označena stavka',
    );
    return '$_temp0';
  }

  @override
  String recapListsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dovršenih popisa',
      few: 'dovršena popisa',
      one: 'dovršen popis',
    );
    return '$_temp0';
  }

  @override
  String get recapSpentTogether => 'potrošeno zajedno';

  @override
  String get recapSpent => 'potrošeno';

  @override
  String get recapWhereItWent => 'Na što je otišlo';

  @override
  String recapChangeLess(int percent) {
    return '$percent% manje nego prethodni mjesec';
  }

  @override
  String recapChangeMore(int percent) {
    return '$percent% više nego prethodni mjesec';
  }

  @override
  String get recapChangeSame => 'Otprilike kao i prethodni mjesec';

  @override
  String recapGoalAt(String name, int percent) {
    return '$name: $percent% ostvareno';
  }

  @override
  String recapGoalSaved(String amount) {
    return '$amount ušteđeno u mjesecu';
  }

  @override
  String recapGoalReached(String name) {
    return 'Cilj postignut: $name';
  }

  @override
  String recapThanksLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zahvala razmijenjeno',
      few: 'zahvale razmijenjene',
      one: 'zahvala razmijenjena',
    );
    return '$_temp0';
  }

  @override
  String recapHighlightBusiestWeek(String range) {
    return 'Najživlji tjedan bio je $range';
  }

  @override
  String recapHighlightTopList(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stavki',
      few: '$count stavke',
      one: '$count stavka',
    );
    return 'Najviše označeno: $name ($_temp0)';
  }

  @override
  String get recapYou => 'Ti';

  @override
  String get recapDone => 'Gotovo';

  @override
  String get goalCelebrationTitle => 'Cilj postignut!';

  @override
  String goalCelebrationBody(String name) {
    return 'Zajedno ste ostvarili cilj: $name.';
  }

  @override
  String goalCelebrationBodySolo(String name) {
    return 'Ostvaren cilj: $name.';
  }

  @override
  String get goalCelebrationButton => 'Odlično';

  @override
  String get checkinCardTitle => 'Vaš zajednički tjedan';

  @override
  String get checkinCardTitleSolo => 'Tvoj tjedan';

  @override
  String get checkinCardBody =>
      'Pogledaj tjedan iza sebe i onaj pred sobom. Treba samo dvije minute.';

  @override
  String get checkinCardAction => 'Započni';

  @override
  String get checkinSkip => 'Preskoči';

  @override
  String get checkinLoadError =>
      'Nije bilo moguće sastaviti tvoj tjedan. Pokušaj ponovno za trenutak.';

  @override
  String get checkinSectionGoals => 'Ciljevi štednje';

  @override
  String get checkinWeekHeadline => 'Evo vašeg zajedničkog tjedna';

  @override
  String get checkinWeekHeadlineSolo => 'Evo tvog tjedna';

  @override
  String checkinEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count događaja',
      few: '$count događaja',
      one: '$count događaj',
    );
    return '$_temp0 u kalendaru';
  }

  @override
  String checkinMore(int count) {
    return '+$count više';
  }

  @override
  String checkinTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stavki označeno',
      few: '$count stavke označene',
      one: '$count stavka označena',
    );
    return '$_temp0';
  }

  @override
  String checkinTickedSplit(int me, int partner, String name) {
    return 'Ti: $me · $name: $partner';
  }

  @override
  String checkinAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count novih stavki dodano',
      few: '$count nove stavke dodane',
      one: '$count nova stavka dodana',
    );
    return '$_temp0';
  }

  @override
  String checkinMoneyHeadline(String amount) {
    return '$amount potrošeno ovaj tjedan';
  }

  @override
  String checkinMoneyExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count troškova',
      few: '$count troška',
      one: '$count trošak',
    );
    return 'kroz $_temp0';
  }

  @override
  String checkinMoneyTop(String category, String amount) {
    return 'Najveća kategorija: $category ($amount)';
  }

  @override
  String checkinBudgetLeft(String amount, String month, String perDay) {
    return '$month: još $amount do kraja mjeseca, ≈ $perDay dnevno';
  }

  @override
  String checkinBudgetLeftOnly(String amount, String month) {
    return '$month: još $amount do kraja mjeseca';
  }

  @override
  String checkinBudgetOver(String amount, String month) {
    return '$month: $amount preko limita';
  }

  @override
  String checkinBudgetUsedUp(String month) {
    return '$month: limit je potrošen';
  }

  @override
  String get checkinGoalsHeadline => 'Kako napreduju tvoji ciljevi';

  @override
  String checkinGoalDelta(String amount) {
    return '$amount ovaj tjedan';
  }

  @override
  String checkinGoalProgress(int percent) {
    return '$percent % postignuto';
  }

  @override
  String get checkinGoalReached => 'Cilj postignut';

  @override
  String get checkinGoalCrossed => 'Postignut ovaj tjedan';

  @override
  String get checkinAheadHeadline => 'Pogled na idući tjedan';

  @override
  String get checkinAheadEvents => 'Događaji';

  @override
  String get checkinAheadPayments => 'Predstojeća plaćanja';

  @override
  String get checkinAheadItems => 'Stavke s rokom';

  @override
  String get checkinQuietTitle => 'Miran tjedan';

  @override
  String get checkinQuietBody =>
      'Nema puno toga za izvijestiti, i to je sasvim u redu. Uživaj u miru.';

  @override
  String get checkinDoneTitle => 'Sve je pregledano';

  @override
  String get checkinDoneBody => 'Vidimo se iduće nedjelje.';

  @override
  String get checkinNotificationTitle => 'Vaš zajednički tjedan je spreman';

  @override
  String get checkinNotificationTitleSolo => 'Tvoj tjedan je spreman';

  @override
  String get checkinNotificationBody =>
      'Odvoji dvije minute za pogled unazad i unaprijed.';

  @override
  String get notifWeeklyCheckin => 'Tjedni pregled nedjeljom';

  @override
  String get plusBenefitScan => 'Skeniranje računa i popisa';

  @override
  String get plusBenefitReceipts => 'Arhiva računa i podsjetnici za garanciju';

  @override
  String get scanReceiptAction => 'Skeniraj račun';

  @override
  String get scanListAction => 'Skeniraj popis';

  @override
  String get scanReading => 'Čitam…';

  @override
  String get scanReceiptFilledBoth =>
      'Iznos i datum popunjeni su s računa. Provjeri ih prije spremanja.';

  @override
  String get scanReceiptFilledAmount =>
      'Iznos je popunjen s računa. Provjeri ga prije spremanja.';

  @override
  String get scanReceiptNoTotal =>
      'Na računu nismo pronašli ukupni iznos. Upiši ga ručno; slika ostaje uz trošak.';

  @override
  String get scanListNoItems =>
      'Na slici nismo pronašli nijednu stavku. Pokušaj s jasnijom slikom.';

  @override
  String get scanListReviewTitle => 'Pronađene stavke';

  @override
  String get scanListReviewHint => 'Uredi ili odznači sve što ti ne treba.';

  @override
  String scanListAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodaj $count stavki',
      few: 'Dodaj $count stavke',
      one: 'Dodaj $count stavku',
    );
    return '$_temp0';
  }

  @override
  String get scanFeedbackQuestion => 'Je li skeniranje uspjelo?';

  @override
  String get scanFeedbackThanks => 'Hvala na povratnoj informaciji!';

  @override
  String get scanFeedbackGood => 'Da, točno je';

  @override
  String get scanFeedbackBad => 'Ne, nije točno';

  @override
  String get scanFeedbackAddComment => 'Dodaj komentar';

  @override
  String get scanFeedbackEditComment => 'Uredi komentar';

  @override
  String get scanFeedbackCommentTitle => 'Reci nam više';

  @override
  String get scanFeedbackCommentHint =>
      'Što je bilo dobro ili loše? Trgovina, rukopis, jezik…';

  @override
  String get scanFeedbackSend => 'Pošalji';

  @override
  String get receiptAttachFailed =>
      'Spremljeno, ali slika računa nije mogla biti priložena.';

  @override
  String get receiptPhotoLoadFailed =>
      'Slika se nije mogla učitati. Provjeri vezu i pokušaj ponovno.';

  @override
  String get receiptsTitle => 'Računi';

  @override
  String get receiptsSearchHint => 'Pretraži račune';

  @override
  String get receiptsAllMonths => 'Svi mjeseci';

  @override
  String get receiptsMonthPickerTitle => 'Filtriraj po mjesecu';

  @override
  String get receiptsEmptyTitle => 'Još nema računa';

  @override
  String get receiptsEmptyBody =>
      'Slike koje priložiš troškovima ili snimiš skeniranjem računa pojavit će se ovdje.';

  @override
  String get receiptsFilteredEmptyTitle => 'Nema odgovarajućih računa';

  @override
  String get receiptsFilteredEmptyBody =>
      'Pokušaj očistiti pretragu ili filtre.';

  @override
  String get receiptsClearFilters => 'Očisti filtre';

  @override
  String get receiptsOpenExpense => 'Otvori trošak';

  @override
  String get warrantiesTitle => 'Garancije';

  @override
  String allWarrantiesRow(int count) {
    return 'Sve garancije ($count)';
  }

  @override
  String get allWarrantiesTitle => 'Sve garancije';

  @override
  String get warrantiesActiveSection => 'Aktivne';

  @override
  String get warrantiesExpiredSection => 'Istekle';

  @override
  String get warrantyEndsToday => 'Istječe danas';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Još $count dana',
      few: 'Još $count dana',
      one: 'Još $count dan',
    );
    return '$_temp0';
  }

  @override
  String warrantyMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Još $count mjeseci',
      few: 'Još $count mjeseca',
      one: 'Još $count mjesec',
    );
    return '$_temp0';
  }

  @override
  String warrantyYearsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Još $count godina',
      few: 'Još $count godine',
      one: 'Još $count godina',
    );
    return '$_temp0';
  }

  @override
  String get warrantyExpired => 'Istekla';

  @override
  String get warrantyChip => 'Garancija';

  @override
  String warrantyUntil(String date) {
    return 'Garancija do $date';
  }

  @override
  String get warrantyPickerTitle => 'Garancija';

  @override
  String get warrantyPreset1Year => '1 godina';

  @override
  String get warrantyPreset2Years => '2 godine';

  @override
  String get warrantyPreset3Years => '3 godine';

  @override
  String get warrantyPickDate => 'Odaberi datum';

  @override
  String get warrantyRemove => 'Ukloni garanciju';

  @override
  String get warrantyNotificationTitle => 'Garancija uskoro istječe';

  @override
  String warrantyNotificationBody(String title, String date) {
    return 'Garancija za $title istječe $date';
  }

  @override
  String get categoryActionRename => 'Preimenuj';

  @override
  String get categoryActionSetBudget => 'Postavi mjesečni budžet';

  @override
  String get categoryActionEditBudget => 'Uredi mjesečni budžet';

  @override
  String get categoryActionDelete => 'Obriši';

  @override
  String categoryBudgetSheetTitle(String category) {
    return 'Budžet za $category';
  }

  @override
  String get categoryBudgetRemove => 'Ukloni budžet';

  @override
  String get categoryBudgetsTitle => 'Budžeti po kategorijama';

  @override
  String get categoryBudgetsSeeAll => 'Prikaži sve';

  @override
  String categoryBudgetPreviewLeft(String category, String amount) {
    return '$category: preostalo $amount ovaj mjesec';
  }

  @override
  String categoryBudgetPreviewLeftAfter(String category, String amount) {
    return '$category: preostaje $amount nakon ovoga';
  }

  @override
  String categoryBudgetPreviewOver(String category, String amount) {
    return '$category: prekoračeno za $amount';
  }

  @override
  String get categoryBudgetAlertTitle => 'Upozorenje za budžet';

  @override
  String categoryBudgetAlert80(String category) {
    return '$category: iskorišteno 80 % mjesečnog budžeta';
  }

  @override
  String categoryBudgetAlert100(String category) {
    return '$category: dosegnuto 100 % mjesečnog budžeta';
  }

  @override
  String get notifBudgetAlerts => 'Upozorenja za budžet';

  @override
  String get trendsTitle => 'Trendovi';

  @override
  String get trendsRange6 => '6 mjeseci';

  @override
  String get trendsRange12 => '12 mjeseci';

  @override
  String get trendsAllCategories => 'Sve';

  @override
  String trendsMoreThanAverage(String amount, int months) {
    return '$amount više od $months-mjesečnog prosjeka';
  }

  @override
  String trendsLessThanAverage(String amount, int months) {
    return '$amount manje od $months-mjesečnog prosjeka';
  }

  @override
  String trendsSameAsAverage(int months) {
    return 'Točno na $months-mjesečnom prosjeku';
  }

  @override
  String trendsAverageLabel(String amount) {
    return 'Prosj. $amount';
  }

  @override
  String trendsEmptyCaption(int months) {
    return 'Nema troškova u zadnjih $months mjeseci';
  }

  @override
  String trendsBarSemantics(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get exportTransactionsAction => 'Izvezi transakcije';

  @override
  String get exportRangeThisMonth => 'Ovaj mjesec';

  @override
  String get exportRangeLast3Months => 'Zadnja 3 mjeseca';

  @override
  String get exportRangeThisYear => 'Ova godina';

  @override
  String get exportRangeEverything => 'Sve';

  @override
  String get exportFailed =>
      'Nije moguće stvoriti datoteku za izvoz. Pokušaj ponovno.';

  @override
  String get csvColDate => 'Datum';

  @override
  String get csvColType => 'Vrsta';

  @override
  String get csvColCategory => 'Kategorija';

  @override
  String get csvColNote => 'Naziv / Bilješka';

  @override
  String get csvColAmount => 'Iznos';

  @override
  String get csvColCurrency => 'Valuta';

  @override
  String get csvColPaidBy => 'Platio/la';

  @override
  String get csvColFund => 'Fond';

  @override
  String get csvColReceipt => 'Račun';

  @override
  String get csvColWarrantyUntil => 'Garancija do';

  @override
  String get csvTypeExpense => 'Trošak';

  @override
  String get csvTypeIncome => 'Prihod';

  @override
  String get csvTypeFundDeposit => 'Uplata u fond';

  @override
  String get csvTypeFundWithdrawal => 'Isplata iz fonda';

  @override
  String get csvYes => 'Da';

  @override
  String get csvNo => 'Ne';

  @override
  String get trendsTooNewCaption => 'Trend će se popuniti kako mjeseci prolaze';

  @override
  String get phoneExportNewCalendarNotGoogle =>
      'Ne vidi se u Google kalendaru. Za to odaberi Google kalendar ispod.';

  @override
  String phoneExportNotInGoogle(String name) {
    return 'Događaji iz Oboje idu u „$name”, koji Google kalendar ne prikazuje. Odaberi Google kalendar da ih vidiš i tamo.';
  }

  @override
  String get phoneExportMoveToGoogle => 'Koristi Google kalendar';

  @override
  String get calendarSyncTooltip => 'Sinkroniziraj s kalendarom';

  @override
  String get calendarSyncSheetTitle => 'Sinkronizacija kalendara';

  @override
  String get calendarSyncSheetHint =>
      'Prikaži kalendare s mobitela u Oboje i dodaj događaje iz Oboje u Google, iCloud ili drugi kalendar na ovom mobitelu. Promjene napravljene tamo vraćaju se u Oboje.';
}
