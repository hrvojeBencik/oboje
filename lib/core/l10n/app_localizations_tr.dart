// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Oboje';

  @override
  String get tabHome => 'Ana sayfa';

  @override
  String get tabLists => 'Listeler';

  @override
  String get tabFinance => 'Para';

  @override
  String get tabCalendar => 'Takvim';

  @override
  String get emptyHomeTitle => 'Hazırsın';

  @override
  String get emptyHomeBody =>
      '+ düğmesiyle bir liste, harcama veya tarih ekle.';

  @override
  String get quickAddTitle => 'Ekle';

  @override
  String get quickAddExpense => 'Harcama';

  @override
  String get quickAddExpenseHint => 'Tutar, kategori, kim ödedi';

  @override
  String get quickAddListItem => 'Liste öğesi';

  @override
  String get quickAddListItemHint => 'Listelerinden herhangi birine';

  @override
  String get quickAddEvent => 'Etkinlik';

  @override
  String get quickAddEventHint => 'Tarih, saat, isteğe bağlı sabitleme';

  @override
  String get emptyListsTitle => 'Henüz liste yok';

  @override
  String get emptyListsBody =>
      'Bir tane oluştur, partnerinin telefonunda da görünsün.';

  @override
  String get emptyListsBodySolo =>
      'Bir tane oluştur ve işleri tek tek işaretlemeye başla.';

  @override
  String get emptyListsAction => 'Yeni liste';

  @override
  String get listsTitle => 'Listeler';

  @override
  String get newList => 'Yeni liste';

  @override
  String get listName => 'Liste adı';

  @override
  String get listTypeLabel => 'Tür';

  @override
  String get listTypeSimple => 'Basit';

  @override
  String get listTypeSimpleHint => 'Hızlı kontrol listesi';

  @override
  String get listTypeComplex => 'Gelişmiş';

  @override
  String get listTypeComplexHint => 'Not, fotoğraf, maliyet, son tarih';

  @override
  String get templateStartFrom => 'Bir şablonla başla';

  @override
  String templateItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe',
    );
    return '$_temp0';
  }

  @override
  String get templateGroceries => 'Haftalık market';

  @override
  String get templateGroceriesItems =>
      'Süt|Ekmek|Yumurta|Meyve|Sebze|Kahve|Makarna|Peynir|Tuvalet kâğıdı';

  @override
  String get templateTrip => 'Seyahat çantası';

  @override
  String get templateTripItems =>
      'Pasaportlar|Şarj aletleri|Diş fırçaları|İlaçlar|Güneş gözlükleri|Mayolar|Priz adaptörü|Yol için atıştırmalık|Okuyacak bir şey';

  @override
  String get templateHosting => 'Misafir yemeği';

  @override
  String get templateHostingItems =>
      'Menüyü planla|İçecekler|Atıştırmalıklar|Buz|Salonu topla|Ek sandalyeler|Çalma listesi|Mumlar';

  @override
  String get templateGifts => 'Hediye fikirleri';

  @override
  String get templateGiftsItems =>
      'Seveceği bir kitap|Konser ya da tiyatro bileti|Giymesi rahat bir şey|Birlikte bir gezi|Ev için bir şey|Elle yazılmış bir kart';

  @override
  String get templateMoving => 'Taşınma';

  @override
  String get templateMovingItems =>
      'Nakliyeci ayarla|Koli ve bant|Her koliyi etiketle|Adres değişikliği|İnterneti taşı|Sayaçları oku|Eski evi temizle|Anahtarları teslim et';

  @override
  String get templateCleaning => 'Bahar temizliği';

  @override
  String get templateCleaningItems =>
      'Pencereler|Buzdolabı|Fırın|Dolaplar|Yatakların altı|Balkon|Perdeler|Banyo fayansları';

  @override
  String get create => 'Oluştur';

  @override
  String itemsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaldı',
      one: '1 kaldı',
      zero: 'Hepsi tamam',
    );
    return '$_temp0';
  }

  @override
  String itemsDone(int done, int total) {
    return '$done/$total tamamlandı';
  }

  @override
  String estimatedSuffix(String amount) {
    return 'tah. $amount';
  }

  @override
  String get listDeleted => 'Liste silindi';

  @override
  String get undo => 'Geri al';

  @override
  String get addItem => 'Öğe ekle';

  @override
  String get doneSection => 'Tamamlananlar';

  @override
  String sharedWith(String name) {
    return '$name ile paylaşıldı';
  }

  @override
  String get sharedWithPartner => 'partnerinle paylaşıldı';

  @override
  String get renameList => 'Listeyi yeniden adlandır';

  @override
  String get deleteList => 'Listeyi sil';

  @override
  String deleteListConfirm(String name) {
    return '\"$name\" silinsin mi? Bu işlem geri alınamaz.';
  }

  @override
  String get itemDeleted => 'Öğe silindi';

  @override
  String get photos => 'Fotoğraflar';

  @override
  String get addPhoto => 'Fotoğraf ekle';

  @override
  String get takePhoto => 'Fotoğraf çek';

  @override
  String get chooseFromLibrary => 'Kitaplıktan seç';

  @override
  String get removePhoto => 'Fotoğrafı kaldır';

  @override
  String dueLabel(String date) {
    return 'son tarih $date';
  }

  @override
  String get emptyFinanceTitle => 'Bu ay harcama yok';

  @override
  String get emptyFinanceBody => 'Üç saniyede eklemek için + düğmesine dokun.';

  @override
  String get emptyFinanceAction => 'Harcama ekle';

  @override
  String get emptyCalendarTitle => 'Plan yok';

  @override
  String get emptyCalendarBody =>
      'İkinizin de hatırlaması gereken bir tarih ekle.';

  @override
  String get emptyCalendarBodySolo => 'Hatırlamak istediğin bir tarih ekle.';

  @override
  String get emptyCalendarAction => 'Yeni etkinlik';

  @override
  String get syncWaiting => 'Senkronize olması bekleniyor';

  @override
  String get syncError =>
      'Bazı değişiklikler kaydedilemedi. Denemeye devam edeceğiz.';

  @override
  String get offlineBar => 'Çevrimdışı · değişiklikler sonra senkronize edilir';

  @override
  String get welcomeTagline => 'İkiniz için listeler, para ve tarihler.';

  @override
  String get continueWithApple => 'Apple ile devam et';

  @override
  String get continueWithGoogle => 'Google ile devam et';

  @override
  String get continueWithEmail => 'E-posta ile devam et';

  @override
  String get termsCaptionLead => 'Devam ederek ';

  @override
  String get termsCaptionTerms => 'Kullanım Koşulları';

  @override
  String get termsCaptionJoin => ' ve ';

  @override
  String get termsCaptionPrivacy => 'Gizlilik Politikası';

  @override
  String get termsCaptionEnd => '’nı kabul etmiş olursun.';

  @override
  String get legalLinkFailed => 'Sayfa açılamadı. Lütfen tekrar dene.';

  @override
  String get emailAuthTitle => 'E-posta';

  @override
  String get emailAuthSubtitle =>
      'Giriş yap ya da ikiniz için bir hesap oluştur.';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String get signIn => 'Giriş yap';

  @override
  String get signUp => 'Kaydol';

  @override
  String get createAccount => 'Hesap oluştur';

  @override
  String get emailHint => 'E-posta';

  @override
  String get passwordHint => 'Şifre';

  @override
  String get forgotPassword => 'Şifreni mi unuttun?';

  @override
  String get resetEmailSent => 'Gelen kutunu kontrol et.';

  @override
  String get invalidEmail => 'Geçerli bir e-posta gir';

  @override
  String get passwordTooShort => 'Şifre en az 8 karakter olmalı';

  @override
  String get continueLabel => 'Devam';

  @override
  String get profileSetupTitle => 'Profilini oluştur';

  @override
  String get profileSetupNameHint => 'Adın';

  @override
  String get profilePhotoChange => 'Fotoğrafı değiştir';

  @override
  String get profilePhotoRemove => 'Fotoğrafı kaldır';

  @override
  String get profileNameRequired => 'Lütfen adını gir';

  @override
  String get genericError => 'Bir şeyler ters gitti. Lütfen tekrar dene.';

  @override
  String get pairingTitle => 'Partnerini davet et';

  @override
  String get pairingInviteSubtitle =>
      'Bu kodu partnerinle paylaş. Girdiğinde ikiniz de buradaki her şeyi görürsünüz. 24 saat geçerli.';

  @override
  String pairingExpiresCaption(String date) {
    return 'Son geçerlilik: $date';
  }

  @override
  String get pairingNewCode => 'Süresi doldu. Yeni kod al';

  @override
  String get pairingShareInvite => 'Daveti paylaş';

  @override
  String get pairingCopyCode => 'Kodu kopyala';

  @override
  String pairingInviteMessage(String appName, String code) {
    return '$appName uygulamasında bana katıl! Uygulamayı buradan indir: https://oboje.app/get\nSonra \"Kodum var\" seçeneğini seç ve şu kodu gir: $code';
  }

  @override
  String get pairingCodeCopied => 'Kod kopyalandı';

  @override
  String get pairingHaveCode => 'Kodum var';

  @override
  String get pairingShowMyCode => 'Kodumu göster';

  @override
  String get pairingContinueSolo => 'Tek başıma devam et';

  @override
  String get pairingCurrencyPickerTitle => 'Para birimi seç';

  @override
  String get currencyPickerSearchHint => 'Koda, ada veya simgeye göre ara';

  @override
  String get currencyPickerCommon => 'Yaygın';

  @override
  String get currencyPickerAll => 'Tüm para birimleri';

  @override
  String get currencyPickerNoResults => 'Para birimi bulunamadı';

  @override
  String get pairingEnterSubtitle =>
      'Partnerinin paylaştığı 6 karakterlik kodu gir.';

  @override
  String get pairingConnect => 'Bağlan';

  @override
  String get pairingInvalidCode => 'Bu kod geçerli değil';

  @override
  String get pairingExpired => 'Bu kodun süresi dolmuş';

  @override
  String get pairingOwnCode => 'Bu senin kendi kodun';

  @override
  String get pairingAlreadyPaired => 'Zaten bağlısın';

  @override
  String get pairingCurrencyMismatch =>
      'Senin alanın ve partnerinin alanı farklı para birimleri kullanıyor, bu yüzden paran taşınamıyor. Bunun yerine sıfırdan başlayabilirsin.';

  @override
  String get pairingSyncIncomplete =>
      'Değişikliklerin henüz gönderilemedi. Bağlantını kontrol edip tekrar dene.';

  @override
  String get pairingUnknownError => 'Bir şeyler ters gitti. Tekrar dene.';

  @override
  String get guestStart => 'Hesap olmadan başla';

  @override
  String get guestOrSignIn => 'veya giriş yap';

  @override
  String get guestAccountTitle => 'Hesabını oluştur';

  @override
  String get guestAccountBodyInvite =>
      'Birini davet etmek için hesap gerekiyor. Listelerin, paran ve tarihlerin seninle gelir.';

  @override
  String get guestAccountBodyPlus =>
      'Oboje Plus için hesap gerekiyor. Listelerin, paran ve tarihlerin seninle gelir.';

  @override
  String get guestAccountBodySettings =>
      'Listelerin, paran ve tarihlerin seninle gelir; bu telefonu kaybetsen de güvende kalır.';

  @override
  String get guestDataTitle => 'Bu telefonda girdiklerin eklensin mi?';

  @override
  String get guestDataBody =>
      'Bu hesapta zaten bir alan var. Listelerini, paranı ve tarihlerini oraya ekleyebiliriz. Alandaki herkes onları görür.';

  @override
  String guestDataMoneyStays(String currency) {
    return 'Harcamaların ve gelirlerin eklenemiyor, çünkü o alan $currency kullanıyor. Bunlar silinecek.';
  }

  @override
  String get guestDataBring => 'Ekle';

  @override
  String get guestDataLeave => 'Sil';

  @override
  String get guestDataLeaveConfirmBody =>
      'Giriş yapmadan önce bu telefonda girdiklerin silinecek. Bu geri alınamaz.';

  @override
  String get settingsGuestTitle => 'Henüz hesabın yok';

  @override
  String get settingsGuestHint =>
      'Her şey yalnızca bu telefonda. Güvende tutmak ve paylaşmak için bir hesap oluştur.';

  @override
  String get settingsGuestAccount => 'Hesap oluştur veya giriş yap';

  @override
  String get settingsGuestErase => 'Bu telefondaki her şeyi sil';

  @override
  String get settingsGuestEraseTitle => 'Her şey silinsin mi?';

  @override
  String get settingsGuestEraseBody =>
      'Listelerin, paran ve tarihlerin bu telefondan silinecek. Başka hiçbir yerde kopyası yok.';

  @override
  String get settingsGuestEraseConfirm => 'Sil';

  @override
  String get bringDataTitle =>
      'Listelerini, paranı ve tarihlerini ortak alana taşımak ister misin?';

  @override
  String get bringDataBody =>
      'Kendi alanına eklediğin her şey ortak alana taşınır ve ikiniz de görürsünüz. Ya da sıfırdan başla: kendi listelerin, paran ve tarihlerin ayrı tutulur; ileride bağlantıyı keserseniz geri gelir.';

  @override
  String get bringDataBring => 'Taşı';

  @override
  String get bringDataFresh => 'Sıfırdan başla';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsProfileSection => 'PROFİL';

  @override
  String get settingsPartnerSection => 'PARTNER';

  @override
  String get settingsInvitePartner => 'Partnerini davet et';

  @override
  String get settingsInvitePartnerHint =>
      'Birlikte plan yapmak için bir kod paylaş';

  @override
  String get settingsPartnershipSection => 'PARTNERLİK';

  @override
  String get settingsSpaceSection => 'ALANIN';

  @override
  String get settingsAccountSection => 'HESAP';

  @override
  String get settingsAppearanceSection => 'GÖRÜNÜM';

  @override
  String get settingsLegalSection => 'YASAL';

  @override
  String get settingsTerms => 'Kullanım koşulları';

  @override
  String get settingsPrivacy => 'Gizlilik politikası';

  @override
  String get settingsAnalytics => 'Anonim kullanım verilerini paylaş';

  @override
  String get settingsAnalyticsHint =>
      'Çiftlerin hangi özellikleri kullandığını görmemize yardımcı olur. Reklam yok, yazdıkların yok, cihaz kimliği yok.';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsHaptics => 'Titreşimli geri bildirim';

  @override
  String get settingsPhoneCalendars => 'Telefon takvimleri';

  @override
  String get settingsPhoneCalendarsHint =>
      'Telefonundaki takvimlerin etkinliklerini ortak etkinliklerinin yanında göster. Bu telefonda kalır ve asla paylaşılmaz.';

  @override
  String get settingsPhoneCalendarsDenied =>
      'Oboje takvimlerini göremiyor. İstediğin zaman telefonunun ayarlarından izin verebilirsin.';

  @override
  String get settingsPhoneCalendarsOpenSettings => 'Ayarları aç';

  @override
  String get settingsPhoneCalendarsPick => 'Gösterilecek takvimler';

  @override
  String get settingsPhoneCalendarsNone => 'Bu telefonda takvim bulunamadı.';

  @override
  String get phoneExport => 'Oboje etkinliklerini takvimime ekle';

  @override
  String get phoneExportHint =>
      'Etkinliklerin telefonunun takviminde görünür ve iki yönde de senkronize kalır.';

  @override
  String get phoneExportExplainerTitle => 'Oboje etkinliklerin takviminde';

  @override
  String get phoneExportExplainerShared =>
      'Oboje ortak etkinliklerinizi ve kendi “Sadece ben” etkinliklerini bu telefondaki bir takvime ekler. Partnerinin “Sadece ben” etkinlikleri gizli kalır.';

  @override
  String get phoneExportExplainerBothWays =>
      'Başlığı, saati ya da yeri orada değiştir, Oboje ikiniz için de günceller. Orada bir etkinliği silersen Oboje\'de de silinir; geri almak için kısa bir süre olur.';

  @override
  String get phoneExportExplainerOff =>
      'İstediğin zaman kapat, Oboje etkinliklerini takviminden kaldırır.';

  @override
  String get phoneExportContinue => 'Devam';

  @override
  String get phoneExportPickTitle => 'Bir takvim seç';

  @override
  String get phoneExportNewCalendar => 'Yeni takvim “Oboje”';

  @override
  String get phoneExportNewCalendarHint =>
      'Oboje etkinliklerini bir arada tutar';

  @override
  String get phoneExportNewCalendarLocal => 'Yalnızca bu telefonda';

  @override
  String get phoneExportUseCalendar => 'Bu takvimi kullan';

  @override
  String get phoneExportCreateFailed =>
      'Bu telefon yeni bir takvim oluşturamadı. Bunun yerine kendi takvimlerinden birini seç.';

  @override
  String get phoneExportUnavailable =>
      'O takvime yeni etkinlik eklenemiyor. Başka birini seç.';

  @override
  String get phoneExportAccountLocal => 'Bu telefonda';

  @override
  String get phoneExportAccountOther => 'Diğer';

  @override
  String phoneExportStatus(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etkinlik',
      one: '1 etkinlik',
    );
    return 'Takvim: $name · $_temp0';
  }

  @override
  String phoneExportSynced(String time) {
    return 'senkronize edildi: $time';
  }

  @override
  String get phoneExportSyncing => 'Senkronize ediliyor…';

  @override
  String get phoneExportSyncNow => 'Şimdi senkronize et';

  @override
  String get phoneExportChangeHint => 'Başka bir takvim seç';

  @override
  String get phoneExportPausedMassDelete =>
      'Duraklatıldı: Pek çok Oboje etkinliği takviminden bir anda kayboldu. Oboje\'de hiçbir şey silinmedi.';

  @override
  String get phoneExportPausedCalendarMissing =>
      'Duraklatıldı: Oboje\'nin kullandığı takvim artık yok. Devam etmek için başka birini seç.';

  @override
  String get phoneExportPausedPermission =>
      'Duraklatıldı: Oboje artık takvimine erişemiyor.';

  @override
  String get phoneExportResume => 'Geri ekle';

  @override
  String get phoneExportChooseCalendar => 'Bir takvim seç';

  @override
  String get phoneExportAllowAccess => 'Erişime izin ver';

  @override
  String get phoneExportPlusLapsed =>
      'Plus bekleniyor. Etkinliklerin takviminde olduğu gibi kalır.';

  @override
  String get phoneExportNeedsAccess =>
      'Oboje\'nin etkinlik ekleyebilmesi için takvimlerine tam erişim gerekiyor. Telefonunun ayarlarından izin verebilirsin.';

  @override
  String get phoneExportRemoved => 'Oboje etkinlikleri takviminden çıkarıldı.';

  @override
  String phoneExportDeletedInPhone(String title) {
    return '“$title” telefonunun takviminde silindi';
  }

  @override
  String get phoneExportBannerTitle => 'Takvim senkronizasyonu duraklatıldı';

  @override
  String get phoneExportBannerReview => 'İncele';

  @override
  String get fromYourPhone => 'Telefonundan';

  @override
  String get deviceEventOpen => 'Takvim’de aç';

  @override
  String get deviceEventNoTitle => '(Başlıksız)';

  @override
  String get deviceEventReadOnlyNote =>
      'Bunu yalnızca sen görebilirsin. Takvim uygulamanda düzenle.';

  @override
  String get settingsDisconnect => 'Bağlantıyı kes';

  @override
  String settingsDisconnectConfirmTitle(String name) {
    return '$name ile bağlantı kesilsin mi?';
  }

  @override
  String get settingsDisconnectConfirmBody =>
      'Ortak listeleriniz, harcamalarınız ve etkinlikleriniz geride kalır ve artık hiçbirinize gösterilmez. Her biriniz kendi alanınıza dönersiniz.';

  @override
  String get settingsCancel => 'Vazgeç';

  @override
  String settingsConnectedSince(String date) {
    return 'Bağlantı tarihi: $date';
  }

  @override
  String get settingsCurrencyLabel => 'Para birimi';

  @override
  String get settingsSignOut => 'Çıkış yap';

  @override
  String get settingsSignOutUnsyncedTitle =>
      'Senkronize edilmemiş değişikliklerle çıkış yapılsın mı?';

  @override
  String settingsSignOutUnsyncedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count değişiklik senkronize edilmedi ve çıkış yaparsan kaybolacak.',
      one: '1 değişiklik senkronize edilmedi ve çıkış yaparsan kaybolacak.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSignOutAnyway => 'Yine de çıkış yap';

  @override
  String get settingsDeleteAccount => 'Hesabı sil';

  @override
  String get settingsDeleteAccountTitle => 'Hesabın silinsin mi?';

  @override
  String settingsDeleteAccountBody(String appName) {
    return 'Bu işlem $appName hesabını ve profilini kalıcı olarak siler, tüm cihazlardaki oturumunu kapatır. Geri alınamaz.\n\nPartnerin paylaştığınız alanı, tüm listeleriniz, paranız ve tarihlerinizle birlikte kendi alanı olarak tutar. Yalnızca sana ait olanlar silinir.\n\nHenüz senkronize edilmemiş değişiklikler kaybolabilir.';
  }

  @override
  String settingsDeleteAccountBodySolo(String appName) {
    return 'Bu işlem $appName hesabını ve profilini kalıcı olarak siler, tüm cihazlardaki oturumunu kapatır. Geri alınamaz.\n\nListelerin, harcamaların, etkinliklerin ve eklerin 30 gün içinde silinir.\n\nHenüz senkronize edilmemiş değişiklikler kaybolabilir.';
  }

  @override
  String settingsDeleteAccountTypeHint(String phrase) {
    return 'Onaylamak için $phrase yaz';
  }

  @override
  String get settingsDeleteAccountPhrase => 'SİL';

  @override
  String get settingsDeleteAccountConfirm => 'Hesabımı sil';

  @override
  String get settingsDeleteAccountOffline =>
      'Çevrimdışısın. Hesabını silmek için internete bağlan. Hiçbir şey silinmedi.';

  @override
  String get settingsDeleteAccountFailed =>
      'Hesabın silinemedi. Hiçbir şey silinmedi. Lütfen tekrar dene.';

  @override
  String settingsVersion(String version) {
    return 'Oboje $version';
  }

  @override
  String get description => 'Açıklama';

  @override
  String get descriptionHint => 'Not, beden, renk ekle…';

  @override
  String get link => 'Bağlantı';

  @override
  String get linkHint => 'Bir bağlantı yapıştır';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get dueDate => 'Son tarih';

  @override
  String get noDueDate => 'Son tarih yok';

  @override
  String get estimatedCost => 'Tahmini maliyet';

  @override
  String get assignedTo => 'Atanan kişi';

  @override
  String get assigneeMe => 'Sen';

  @override
  String get assigneePartner => 'Partner';

  @override
  String get formerPartner => 'Eski partner';

  @override
  String get assigneeNobody => 'Kimse';

  @override
  String get markPurchased => 'Satın alındı olarak işaretle';

  @override
  String get purchased => 'Satın alındı';

  @override
  String get undoPurchase => 'Geri al';

  @override
  String get purchasedSnack => 'Satın alımlarına eklendi';

  @override
  String get addExpense => 'Harcama ekle';

  @override
  String get save => 'Kaydet';

  @override
  String get quickAddItemTitle => 'Öğe ekle';

  @override
  String get add => 'Ekle';

  @override
  String get comingSoon => 'Yakında';

  @override
  String get createListFirst => 'Önce bir liste oluştur';

  @override
  String itemAddedTo(String list) {
    return 'Eklendi: $list';
  }

  @override
  String get addTransactionTitle => 'İşlem ekle';

  @override
  String get addIncome => 'Gelir ekle';

  @override
  String get addToFund => 'Birikime ekle';

  @override
  String get withdrawFromFund => 'Çek';

  @override
  String get saveChanges => 'Değişiklikleri kaydet';

  @override
  String get closeLabel => 'Kapat';

  @override
  String get deleteTransactionAction => 'İşlemi sil';

  @override
  String get deleteTransactionConfirmTitle => 'Bu işlem silinsin mi?';

  @override
  String get deleteTransactionConfirmBody => 'İkiniz için de kaldırılır.';

  @override
  String get discardExpenseTitle => 'Bu harcamadan vazgeçilsin mi?';

  @override
  String get discardEntryTitle => 'Bu kayıttan vazgeçilsin mi?';

  @override
  String get discardEventTitle => 'Bu etkinlikten vazgeçilsin mi?';

  @override
  String get discardEntryBody => 'Girdiklerin kaybolacak.';

  @override
  String get discardAction => 'At';

  @override
  String get keepEditingAction => 'Düzenlemeye devam et';

  @override
  String get numpadDecimal => 'Ondalık ayırıcı';

  @override
  String get titleFieldHint => 'Ne için?';

  @override
  String chipPaidBy(String name) {
    return 'Ödeyen: $name';
  }

  @override
  String get chipPaidByYou => 'Ödeyen: Sen';

  @override
  String get paidByYou => 'ödeyen: sen';

  @override
  String get chipDateYesterday => 'Dün';

  @override
  String get chipDatePick => 'Tarih seç';

  @override
  String get chipDone => 'Tamam';

  @override
  String get chipPaidByTitle => 'Ödeyen';

  @override
  String get chipDateTitle => 'Tarih';

  @override
  String get chipCategoryTitle => 'Kategori';

  @override
  String get chipFundTitle => 'Birikim';

  @override
  String amountSemanticsEmpty(String currency) {
    return 'Tutar, sıfır $currency';
  }

  @override
  String amountSemanticsWhole(int whole, String currency) {
    return 'Tutar, $whole $currency';
  }

  @override
  String amountSemanticsFraction(
    int whole,
    String currency,
    int fraction,
    String unit,
  ) {
    return 'Tutar, $whole $currency ve $fraction $unit';
  }

  @override
  String get fractionUnitCents => 'kuruş';

  @override
  String get fractionUnitThousandths => 'binde';

  @override
  String get typeExpense => 'Harcama';

  @override
  String get typeIncome => 'Gelir';

  @override
  String get typeFund => 'Birikim';

  @override
  String get payerMe => 'Sen';

  @override
  String get payerShared => 'Ortak';

  @override
  String get today => 'Bugün';

  @override
  String get note => 'Not';

  @override
  String get noteHint => 'Not ekle';

  @override
  String get receipt => 'Fiş';

  @override
  String get addReceipt => 'Fiş ekle';

  @override
  String get hasReceipt => 'Fişi var';

  @override
  String get chooseCategory => 'Kategori seç';

  @override
  String get chooseFund => 'Birikim seç';

  @override
  String get transactionSaved => 'İşlem kaydedildi';

  @override
  String get editTransactionTitle => 'İşlemi düzenle';

  @override
  String get transactionDeleted => 'İşlem silindi';

  @override
  String get financeTitle => 'Para';

  @override
  String monthSpend(String month) {
    return '$month HARCAMASI';
  }

  @override
  String get segmentTransactions => 'İşlemler';

  @override
  String get segmentFunds => 'Birikimler';

  @override
  String get filterAll => 'Tümü';

  @override
  String get todayLabel => 'BUGÜN';

  @override
  String get yesterdayLabel => 'DÜN';

  @override
  String paidBy(String name) {
    return 'ödeyen: $name';
  }

  @override
  String get newFund => 'Yeni birikim';

  @override
  String get editFund => 'Birikimi düzenle';

  @override
  String get deleteFund => 'Birikimi sil';

  @override
  String get fundNotEmpty =>
      'Bu birikimi silmeden önce bakiyeyi sıfıra kadar çek.';

  @override
  String get fundInUse => 'Bu birikim yinelenen bir kuralda kullanılıyor';

  @override
  String get insufficientFunds => 'Bu birikimde yeterli para yok.';

  @override
  String availableBalance(String amount) {
    return 'Kullanılabilir: $amount';
  }

  @override
  String get fundName => 'Birikim adı';

  @override
  String get fundTarget => 'Hedef tutar';

  @override
  String get fundDeadlineLabel => 'Son tarih';

  @override
  String get fundGoalTitle => 'Hedef';

  @override
  String get fundGoalOptional => 'İsteğe bağlı';

  @override
  String get fundIconTitle => 'Simge';

  @override
  String get fundByTitle => 'Tarih';

  @override
  String get fundClear => 'Temizle';

  @override
  String fundSaveMonthly(String amount, String month) {
    return 'Ayda $amount biriktir, hedef: $month';
  }

  @override
  String get fundDatePassed => 'Hedef tarih geçti';

  @override
  String fundDeadline(String date) {
    return 'hedef $date';
  }

  @override
  String fundOf(String current, String target) {
    return '$current / $target';
  }

  @override
  String get goalReached => 'Hedefe ulaşıldı';

  @override
  String toGo(String amount) {
    return '$amount kaldı';
  }

  @override
  String get fundBalanceLabel => 'BAKİYE';

  @override
  String get deposit => 'Yatır';

  @override
  String get withdraw => 'Çek';

  @override
  String get history => 'Geçmiş';

  @override
  String get emptyFundsTitle => 'Henüz birikim yok';

  @override
  String get emptyFundsBody =>
      'Birlikte bir şey için biriktirmeye başlamak üzere bir tane oluştur.';

  @override
  String get emptyFundsBodySolo =>
      'Bir şey için biriktirmeye başlamak üzere bir tane oluştur.';

  @override
  String get recurringTitle => 'Yinelenenler';

  @override
  String get newRecurring => 'Yeni yinelenen';

  @override
  String get editRecurring => 'Yineleneni düzenle';

  @override
  String get frequencyWeekly => 'Haftalık';

  @override
  String get frequencyMonthly => 'Aylık';

  @override
  String get frequencyYearly => 'Yıllık';

  @override
  String nextRun(String date) {
    return 'sonraki: $date';
  }

  @override
  String get firstRun => 'İlk tarih';

  @override
  String get ruleDeleted => 'Kural silindi';

  @override
  String get emptyRecurringTitle => 'Henüz yinelenen kural yok';

  @override
  String get emptyRecurringBody =>
      'Her hafta, ay veya yıl tekrarlanan fatura ve transferler için bir tane ekle.';

  @override
  String get recurringSubscription => 'Abonelik';

  @override
  String get recurringSubscriptionHint => 'Yayın, uygulama, üyelik';

  @override
  String get recurringSectionSubscriptions => 'Abonelikler';

  @override
  String get recurringSectionBills => 'Faturalar';

  @override
  String get recurringSectionIncome => 'Gelir ve birikim';

  @override
  String get recurringEveryMonth => 'Her ay çıkan';

  @override
  String recurringPerMonth(String amount) {
    return 'Ayda $amount';
  }

  @override
  String recurringPerYear(String amount) {
    return 'Yılda $amount';
  }

  @override
  String recurringSubscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonelik',
    );
    return '$_temp0';
  }

  @override
  String get recurringDueToday => 'bugün';

  @override
  String get recurringDueTomorrow => 'yarın';

  @override
  String recurringDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün sonra',
    );
    return '$_temp0';
  }

  @override
  String get recurringPaused => 'Duraklatıldı';

  @override
  String recurringEntryActive(int count) {
    return '$count etkin';
  }

  @override
  String get recurringEntryEmpty => 'Kira, abonelikler ekle…';

  @override
  String get categoriesTitle => 'Kategoriler';

  @override
  String get categoryName => 'Kategori adı';

  @override
  String get newCategory => 'Yeni kategori';

  @override
  String get renameCategory => 'Kategoriyi yeniden adlandır';

  @override
  String get categoryInUse =>
      'Bu kategori bir işlemde kullanılıyor ve silinemez.';

  @override
  String get categoryDeleted => 'Kategori silindi';

  @override
  String get kindExpense => 'Harcama';

  @override
  String get kindIncome => 'Gelir';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get calendarTitle => 'Takvim';

  @override
  String get todayGroup => 'BUGÜN';

  @override
  String get thisWeekGroup => 'BU HAFTA';

  @override
  String get laterGroup => 'DAHA SONRA';

  @override
  String get earlier => 'Öncesi';

  @override
  String get allDay => 'Tüm gün';

  @override
  String get newEvent => 'Yeni etkinlik';

  @override
  String get editEvent => 'Etkinliği düzenle';

  @override
  String get eventTitleHint => 'Etkinlik başlığı';

  @override
  String get location => 'Konum';

  @override
  String get locationHint => 'Konum';

  @override
  String get reminder => 'Hatırlatıcı';

  @override
  String get reminderNone => 'Yok';

  @override
  String get reminder15m => '15 dk';

  @override
  String get reminder1h => '1 saat';

  @override
  String get reminder1d => '1 gün';

  @override
  String get reminder1w => '1 hafta';

  @override
  String get noReminder => 'Hatırlatıcı yok';

  @override
  String remindBefore(String label) {
    return '$label önce hatırlat';
  }

  @override
  String reminderBody(String label, String time) {
    return '$label sonra · $time';
  }

  @override
  String get pinCountdown => 'Geri sayımı Ana sayfada sabitle';

  @override
  String get showCountdownOnHome => 'Geri sayımı Ana sayfada göster';

  @override
  String get deleteEvent => 'Etkinliği sil';

  @override
  String deleteEventConfirm(String title) {
    return '\"$title\" silinsin mi? Bu işlem geri alınamaz.';
  }

  @override
  String get eventDeleted => 'Etkinlik silindi';

  @override
  String deleteRepeatingEventConfirm(String title) {
    return '\"$title\" ve tüm tekrarları silinsin mi? Henüz tek tek istisna yok, bu yüzden tüm seri silinir. Bu işlem geri alınamaz.';
  }

  @override
  String get eventEnds => 'Bitiş';

  @override
  String get eventEndDate => 'Bitiş tarihi';

  @override
  String get eventEndTime => 'Bitiş saati';

  @override
  String get eventEndError => 'Bitiş, başlangıçtan sonra olmalı.';

  @override
  String get repeat => 'Tekrar';

  @override
  String get repeatNever => 'Asla';

  @override
  String get repeatDaily => 'Günlük';

  @override
  String get repeatWeekly => 'Haftalık';

  @override
  String get repeatEveryTwoWeeks => '2 haftada bir';

  @override
  String get repeatMonthly => 'Aylık';

  @override
  String get repeatYearly => 'Yıllık';

  @override
  String get repeatUntil => 'Bitiş';

  @override
  String get repeatUntilDate => 'Bitiş tarihi';

  @override
  String get repeatUntilError => 'Bitiş tarihi ilk tekrardan önce.';

  @override
  String get repeatSeriesNote => 'Değişiklikler tüm seriye uygulanır.';

  @override
  String repeatsUntil(String rule, String date) {
    return '$rule · bitiş $date';
  }

  @override
  String get eventWhatsHappening => 'Ne planlıyorsun?';

  @override
  String get addEvent => 'Etkinlik ekle';

  @override
  String get eventChipDate => 'Tarih';

  @override
  String get eventChipTime => 'Saat';

  @override
  String get eventChipMore => 'Daha fazla';

  @override
  String get eventMoreTitle => 'Daha fazla';

  @override
  String get eventPinned => 'Sabitlendi';

  @override
  String get eventAudienceTogether => 'Birlikte';

  @override
  String get eventAudienceJustMe => 'Sadece ben';

  @override
  String get eventPersonalYou => 'Sadece sen';

  @override
  String eventPersonalPartner(String name) {
    return 'Sadece $name';
  }

  @override
  String get tomorrow => 'Yarın';

  @override
  String get thisWeekend => 'Bu hafta sonu';

  @override
  String get nextWeek => 'Gelecek hafta';

  @override
  String get eventStarts => 'Başlangıç';

  @override
  String get eventLastDay => 'Son gün';

  @override
  String get durationHalfHour => '30 dk';

  @override
  String get durationOneHour => '1 saat';

  @override
  String get durationTwoHours => '2 saat';

  @override
  String get durationEvening => 'Tüm akşam';

  @override
  String get durationNoEnd => 'Bitiş yok';

  @override
  String get repeatEveryDay => 'Her gün';

  @override
  String get repeatEveryWeek => 'Her hafta';

  @override
  String get repeatEveryTwoWeeksPhrase => '2 haftada bir';

  @override
  String get repeatEveryMonth => 'Her ay';

  @override
  String get repeatEveryYear => 'Her yıl';

  @override
  String eventSummaryRepeat(String rule, String when) {
    return '$rule · başlangıç $when';
  }

  @override
  String eventSummaryUntil(String summary, String date) {
    return '$summary · bitiş $date';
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
    return 'Zaman: $summary. Tarihi değiştirmek için dokun.';
  }

  @override
  String reminderChipValue(String label) {
    return '$label önce';
  }

  @override
  String get calendarWeek => 'Hafta';

  @override
  String get calendarMonth => 'Ay';

  @override
  String get calendarToday => 'Bugün';

  @override
  String get calendarNothingThisDay => 'Bu gün için plan yok';

  @override
  String calendarDayLabel(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etkinlik',
      one: '1 etkinlik',
      zero: 'etkinlik yok',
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
      other: '$days gün',
      one: '$days gün',
      zero: 'Bugün',
    );
    return 'SABİTLENDİ · $_temp0';
  }

  @override
  String get seeAll => 'Tümünü gör';

  @override
  String get homeActiveLists => 'Aktif listeler';

  @override
  String get homeUpcoming => 'Yaklaşanlar';

  @override
  String get homeRecentActivity => 'Son hareketler';

  @override
  String homeSpentTogether(String month) {
    return '$month ayında birlikte harcanan';
  }

  @override
  String homeSpent(String month) {
    return '$month ayında harcanan';
  }

  @override
  String get homeInviteTitle => 'Birlikte daha iyi';

  @override
  String get homeInviteBody =>
      'Partnerini davet et ve burada eklediğin her şeyi paylaş.';

  @override
  String get homeInviteAction => 'Davet et';

  @override
  String get homeInviteDismiss => 'Kapat';

  @override
  String homeExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count harcama',
    );
    return '$_temp0';
  }

  @override
  String activityAddedItem(String name, String item, String list) {
    return '$name ekledi: $item · $list';
  }

  @override
  String activityAddedItems(String name, int count, String list) {
    return '$name ekledi: $count öğe · $list';
  }

  @override
  String activityCheckedItem(String name, String item, String list) {
    return '$name işaretledi: $item · $list';
  }

  @override
  String activityCheckedItems(String name, int count, String list) {
    return '$name işaretledi: $count öğe · $list';
  }

  @override
  String checkedByCaption(String name) {
    return 'işaretleyen: $name';
  }

  @override
  String activityLoggedExpense(String name, String amount) {
    return '$name $amount harcama ekledi';
  }

  @override
  String activityLoggedExpenseIn(String name, String amount, String category) {
    return '$name $amount harcama ekledi · $category';
  }

  @override
  String activityAddedEvent(String name, String title, String date) {
    return '$name etkinlik ekledi: $title · $date';
  }

  @override
  String partnerActive(String name, String ago) {
    return '$name aktif · $ago';
  }

  @override
  String partnerJoined(String name) {
    return '$name katıldı';
  }

  @override
  String get partnerJoinedGeneric => 'Partnerin katıldı';

  @override
  String partnerDeletedAccount(String name) {
    return '$name hesabını sildi. Listelerin, paran ve tarihlerin hâlâ burada.';
  }

  @override
  String get partnerDeletedAccountGeneric =>
      'Partnerin hesabını sildi. Listelerin, paran ve tarihlerin hâlâ burada.';

  @override
  String get pinHintTitle => 'Bir etkinliği sabitle';

  @override
  String get pinHintBody =>
      'Takvim’de bir tarihi sabitle, burada geri sayım olarak görünsün.';

  @override
  String get openCalendar => 'Takvim’i aç';

  @override
  String get relativeJustNow => 'az önce';

  @override
  String relativeMinutesAgo(int count) {
    return '$count dk önce';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count sa önce';
  }

  @override
  String get relativeYesterday => 'dün';

  @override
  String relativeDaysAgo(int count) {
    return '$count gün önce';
  }

  @override
  String get splashOffline => 'Sunucuya ulaşılamıyor. Yeniden deneniyor…';

  @override
  String get splashRetry => 'Yeniden dene';

  @override
  String countdownDaysShort(int days) {
    return '$days g';
  }

  @override
  String get countdownTomorrow => 'Yarın';

  @override
  String get pinnedLabel => 'Sabitlendi';

  @override
  String get syncDone => 'Senkronize edildi';

  @override
  String get budget => 'Bütçe';

  @override
  String get budgetOptional => 'Bütçe (isteğe bağlı)';

  @override
  String get budgetNone => 'Bütçe yok';

  @override
  String get budgetSet => 'Bütçe belirle';

  @override
  String get budgetEdit => 'Bütçeyi düzenle';

  @override
  String get budgetRemove => 'Bütçeyi kaldır';

  @override
  String get budgetSpentSoFar => 'Şimdiye kadar harcanan';

  @override
  String budgetOf(String spent, String budget) {
    return '$spent / $budget';
  }

  @override
  String budgetRemaining(String amount) {
    return '$amount kaldı';
  }

  @override
  String budgetOverBy(String amount) {
    return '$amount bütçe aşımı';
  }

  @override
  String budgetSemantics(
    String budget,
    String spent,
    String planned,
    String status,
  ) {
    return 'Bütçe $budget. $spent harcandı, $planned planlandı. $status';
  }

  @override
  String get delete => 'Sil';

  @override
  String get doneAction => 'Tamam';

  @override
  String get swipeDeleteHint => 'Silmek için sola kaydır';

  @override
  String get deleteItemConfirmTitle => 'Bu öğe silinsin mi?';

  @override
  String get deleteItemConfirmBody => 'İkiniz için de kaldırılır.';

  @override
  String get deleteConfirmBodySolo => 'Kaldırılacak.';

  @override
  String get itemSaved => 'Kaydedildi';

  @override
  String get itemTitleHint => 'Öğe';

  @override
  String get itemNotesHint => 'Not ekle';

  @override
  String get chipPrice => 'Fiyat';

  @override
  String get chipPriceRemove => 'Fiyatı kaldır';

  @override
  String get chipAssignee => 'Atanan';

  @override
  String get chipLink => 'Bağlantı';

  @override
  String get dueTomorrow => 'Yarın';

  @override
  String get dueThisWeekend => 'Bu hafta sonu';

  @override
  String get dueNextWeek => 'Gelecek hafta';

  @override
  String get dueCalendar => 'Tarih seç';

  @override
  String get dueDateTitle => 'Son tarih';

  @override
  String get assigneeTitle => 'Atanan kişi';

  @override
  String get linkTitle => 'Bağlantı';

  @override
  String get settingsLanguageSection => 'DİL';

  @override
  String get settingsLanguageSystem => 'Cihaz dili';

  @override
  String get onboardingTitle => 'Alanını birlikte kuralım';

  @override
  String get onboardingShoppingList => 'Bir alışveriş listesi başlat';

  @override
  String get onboardingExpense => 'Ortak bir harcama ekle';

  @override
  String get onboardingExpenseSolo => 'Bir harcama ekle';

  @override
  String get onboardingEvent => 'Hatırlanacak bir tarih ekle';

  @override
  String get onboardingSkip => 'Şimdilik geç';

  @override
  String get onboardingShoppingListName => 'Alışveriş';

  @override
  String settingsCurrencyChangeTitle(String code) {
    return 'Para birimi $code olarak değiştirilsin mi?';
  }

  @override
  String settingsCurrencyChangeBody(String name) {
    return 'İkiniz de tutarları $name cinsinden göreceksiniz. Mevcut tutarlar dönüştürülmez.';
  }

  @override
  String settingsCurrencyChangeBodySolo(String name) {
    return 'Tutarlar $name cinsinden gösterilecek. Mevcut tutarlar dönüştürülmez.';
  }

  @override
  String get settingsCurrencyChangeConfirm => 'Değiştir';

  @override
  String get settingsCurrencyOffline =>
      'Çevrimdışısın. Para birimini değiştirmek için internete bağlan.';

  @override
  String get oftenAdded => 'Sık eklenenler';

  @override
  String get startShopping => 'Alışverişe başla';

  @override
  String shoppingProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get shoppingInCart => 'Sepette';

  @override
  String get shoppingAllDone => 'Hepsi tamam';

  @override
  String get shoppingAllDoneBody => 'Her şey sepette.';

  @override
  String get shoppingFinish => 'Bitir';

  @override
  String get logAsExpense => 'Harcama olarak kaydet';

  @override
  String listExpenseNote(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe',
      one: '1 öğe',
    );
    return '$name · $_temp0';
  }

  @override
  String get expenseLogged => 'Harcama kaydedildi';

  @override
  String get clearTickedItems => 'İşaretlenenleri temizle';

  @override
  String itemsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe kaldırıldı',
      one: '1 öğe kaldırıldı',
    );
    return '$_temp0';
  }

  @override
  String get shoppingEmpty => 'Alınacak bir şey kalmadı';

  @override
  String get overviewEntryTitle => 'Harcama özeti';

  @override
  String get overviewEntrySubtitle => 'Kategoriye ve ödeyene göre';

  @override
  String get overviewTitle => 'Harcamalar';

  @override
  String get overviewTotalCaption => 'TOPLAM HARCAMA';

  @override
  String get overviewFirstMonth => 'İlk ay';

  @override
  String overviewLess(String amount, String month) {
    String _temp0 = intl.Intl.selectLogic(month, {'other': ''});
    return 'Geçen aya göre $amount az$_temp0';
  }

  @override
  String overviewMore(String amount, String month) {
    String _temp0 = intl.Intl.selectLogic(month, {'other': ''});
    return 'Geçen aya göre $amount fazla$_temp0';
  }

  @override
  String overviewSame(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {'other': ''});
    return 'Geçen ayla aynı$_temp0';
  }

  @override
  String get overviewByCategory => 'Kategoriye göre';

  @override
  String get overviewUncategorized => 'Kategorisiz';

  @override
  String get overviewWhoPaid => 'Kim ödedi';

  @override
  String overviewYouPaid(String amount) {
    return 'Sen $amount ödedin';
  }

  @override
  String overviewPartnerPaid(String name, String amount) {
    return '$name $amount ödedi';
  }

  @override
  String overviewSharedPaid(String amount) {
    return 'Ortak $amount';
  }

  @override
  String get overviewDaily => 'Günlük ritim';

  @override
  String overviewEmptyTitle(String month) {
    return '$month ayında harcama yok';
  }

  @override
  String get overviewEmptyBody => 'Bir harcama ekle, burada görünsün.';

  @override
  String get overviewPrevMonth => 'Önceki ay';

  @override
  String get overviewNextMonth => 'Sonraki ay';

  @override
  String overviewCategorySemantics(String name, int percent) {
    return '$name yüzde $percent';
  }

  @override
  String overviewChartSemantics(String summary) {
    return 'Kategoriye göre harcama: $summary';
  }

  @override
  String overviewDailySemantics(int day) {
    return 'Günlük harcama, en yüksek $day. gün';
  }

  @override
  String get shortcutAddToList => 'Listeye ekle';

  @override
  String get shortcutLogExpense => 'Harcama gir';

  @override
  String get shortcutAddEvent => 'Etkinlik ekle';

  @override
  String get shortcutStartShopping => 'Alışverişe başla';

  @override
  String deepLinkItemAdded(String item, String list) {
    return '$item eklendi · $list';
  }

  @override
  String get widgetWhenToday => 'Bugün';

  @override
  String get widgetWhenTomorrow => 'Yarın';

  @override
  String widgetWhenInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün sonra',
      one: '$count gün sonra',
    );
    return '$_temp0';
  }

  @override
  String get widgetNoUpcoming => 'Yaklaşan tarih yok';

  @override
  String get widgetNoUpcomingHint => 'Birlikte bir şeyler planlayın.';

  @override
  String get widgetNoUpcomingHintSolo => 'Burada görmek için bir tarih ekle.';

  @override
  String get widgetNotPaired => 'Henüz eşleşmedin';

  @override
  String get widgetNoLists => 'Henüz liste yok';

  @override
  String get widgetListDone => 'Alınacak bir şey yok';

  @override
  String widgetMore(int count) {
    return '+$count daha';
  }

  @override
  String pushPrimerTitle(String name) {
    return '$name bir şey eklediğinde haber verelim mi?';
  }

  @override
  String get pushPrimerTitleNoName =>
      'Partnerin bir şey eklediğinde haber verelim mi?';

  @override
  String get pushPrimerBody =>
      'Ortak listeler, harcamalar ve planlar hakkında haber veririz. Neyi istediğini sen seçersin, sessiz saatler de ayarlayabilirsin.';

  @override
  String get pushPrimerAccept => 'Aç';

  @override
  String get pushPrimerDecline => 'Şimdi değil';

  @override
  String get pushToastOpen => 'Aç';

  @override
  String get settingsNotificationsSection => 'BİLDİRİMLER';

  @override
  String get notifEnabled => 'Bildirimler';

  @override
  String get notifLists => 'Liste değişiklikleri';

  @override
  String get notifExpenses => 'Harcamalar';

  @override
  String get notifCalendar => 'Takvim';

  @override
  String get notifQuietHours => 'Sessiz saatler';

  @override
  String get notifQuietFrom => 'Başlangıç';

  @override
  String get notifQuietTo => 'Bitiş';

  @override
  String get notifQuietHint => 'Bu saatler arasında bildirim gelmez.';

  @override
  String get notifSystemOff =>
      'Oboje için bildirimler telefonunun ayarlarında kapalı. İstediğin zaman oradan açabilirsin.';

  @override
  String get plusHeroSubtitle => 'ikiniz için';

  @override
  String get plusHeroSubtitleSolo =>
      'senin için, partnerin katıldığında onun için de';

  @override
  String get plusBadge => 'Plus';

  @override
  String get plusBenefitsTitle => 'Neler kazanırsınız';

  @override
  String get plusBenefitPhotos => 'Öğelere fotoğraf ve fişler';

  @override
  String get plusBenefitBudgets => 'Liste ve kategori bütçeleri';

  @override
  String get plusBenefitOverview =>
      'Harcama özeti, eğilimler ve CSV dışa aktarma';

  @override
  String get plusBenefitGoals => 'Birden fazla birikim hedefi';

  @override
  String get plusBenefitWidgets => 'Ana ekran widget’ları';

  @override
  String get plusBenefitPhoneCalendars =>
      'Telefon takvimiyle iki yönlü senkronizasyon';

  @override
  String get plusBenefitAppIcons => 'Alternatif uygulama simgeleri';

  @override
  String get plusPlanYearly => 'Yıllık';

  @override
  String get plusPlanMonthly => 'Aylık';

  @override
  String get plusSavePercent => '%37 tasarruf et';

  @override
  String plusPricePerYear(String price) {
    return '$price/yıl';
  }

  @override
  String plusPricePerMonth(String price) {
    return '$price/ay';
  }

  @override
  String get plusPlaceholderYearlyPrice => '€29,99';

  @override
  String get plusPlaceholderMonthlyPrice => '€3,99';

  @override
  String get plusStartTrial => '7 günlük ücretsiz denemeyi başlat';

  @override
  String get plusComingSoon => 'Yakında';

  @override
  String get plusRestore => 'Satın alımları geri yükle';

  @override
  String get plusSmallPrint =>
      'Abonelik, iptal edene kadar otomatik olarak yenilenir. App Store veya Google Play ayarlarından istediğin zaman iptal edebilirsin.';

  @override
  String get plusTerms => 'Koşullar';

  @override
  String get plusPrivacy => 'Gizlilik';

  @override
  String get plusReassurance => 'Tek abonelik iki partneri de kapsar';

  @override
  String get plusReassuranceSolo => 'Partnerin katıldığında Plus onu da kapsar';

  @override
  String get plusNoticeUnavailable => 'Satın alma henüz kullanılamıyor.';

  @override
  String get plusNoticeRestored => 'Satın alımlar geri yüklendi.';

  @override
  String get plusNoticeNothingToRestore => 'Geri yüklenecek bir şey yok.';

  @override
  String get plusNoticeFailed => 'Bir şeyler ters gitti. Lütfen tekrar dene.';

  @override
  String get plusSubscribe => 'Abone ol';

  @override
  String get plusNoticeNetwork =>
      'Bağlantı yok. İnternetini kontrol edip tekrar dene.';

  @override
  String get plusNoticeNotAllowed =>
      'Bu cihazda veya hesapta satın alma izni yok.';

  @override
  String get plusNoticePending => 'Satın alman onay bekliyor.';

  @override
  String plusSettingsActiveUntil(String date) {
    return '$date tarihine kadar aktif';
  }

  @override
  String get plusSettingsFree => 'Ücretsiz';

  @override
  String get plusGoalLockedHint =>
      'İkinci bir birikim hedefi Oboje Plus ile gelir';

  @override
  String get widgetLocked => 'Oboje Plus ile aç';

  @override
  String get monthlyBudgetTitle => 'Bu ayın bütçesi';

  @override
  String get monthlyBudgetEmptyPrompt => 'Aylık limit belirle';

  @override
  String get monthlyBudgetSheetTitle => 'Aylık limit';

  @override
  String get monthlyBudgetRemove => 'Limiti kaldır';

  @override
  String monthlyBudgetOfLimit(String limit) {
    return '/ $limit';
  }

  @override
  String monthlyBudgetLeft(String amount) {
    return '$amount kaldı';
  }

  @override
  String monthlyBudgetOver(String amount) {
    return '$amount aşıldı';
  }

  @override
  String monthlyBudgetDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün kaldı',
      one: '1 gün kaldı',
    );
    return '$_temp0';
  }

  @override
  String monthlyBudgetPerDay(String amount) {
    return 'günde ≈ $amount';
  }

  @override
  String monthlyBudgetLeftThisMonth(String amount) {
    return 'Bu ay $amount kaldı';
  }

  @override
  String monthlyBudgetLeftAfterThis(String amount) {
    return 'Bundan sonra $amount kalır';
  }

  @override
  String monthlyBudgetOverTheLimit(String amount) {
    return 'Limiti $amount aşıyor';
  }

  @override
  String get monthlyBudgetOffline =>
      'Çevrimdışısın. Aylık limiti güncellemek için internete bağlan.';

  @override
  String monthlyBudgetSemantics(String spent, String limit, String status) {
    return 'Bu ayın bütçesi: $limit limitten $spent harcandı, $status';
  }

  @override
  String get settingsAboutSection => 'HAKKINDA';

  @override
  String get whatsNewTitle => 'Yenilikler';

  @override
  String whatsNewSheetTitle(String version) {
    return '$version yenilikleri';
  }

  @override
  String get whatsNewGotIt => 'Tamam';

  @override
  String whatsNewVersionLabel(String version) {
    return 'Sürüm $version';
  }

  @override
  String get whatsNew110CalendarSyncTitle =>
      'Telefon takvimiyle senkronizasyon';

  @override
  String get whatsNew110CalendarSyncBody =>
      'Ortak etkinlikler seçtiğin takvime eklenir, orada yaptığın değişiklikler Oboje\'ye geri gelir.';

  @override
  String get whatsNew110MoneyToolsTitle => 'Daha akıllı bütçe';

  @override
  String get whatsNew110MoneyToolsBody =>
      'Kategori bütçeleri ve %80 ile %100\'de uyarı, aylar boyunca eğilimler ve CSV dışa aktarma.';

  @override
  String get whatsNew110ReceiptArchiveTitle => 'Fiş arşivi';

  @override
  String get whatsNew110ReceiptArchiveBody =>
      'Tüm fişler tek yerde; garanti bitiş tarihi ve bitmeden bir ay önce hatırlatma.';

  @override
  String get whatsNew110BudgetTitle => 'Aylık harcama limiti';

  @override
  String get whatsNew110BudgetBody =>
      'Para sekmesinde aylık limit belirle, harcama eklerken ne kadar kaldığını gör.';

  @override
  String get whatsNew110ReceiptTitle => 'Fiş tarama';

  @override
  String get whatsNew110ReceiptBody =>
      'Fişin fotoğrafını çek; tutar ve tarih otomatik dolsun, fotoğraf harcamayla kalsın.';

  @override
  String get whatsNew110ScanListTitle => 'Alışveriş listesi tarama';

  @override
  String get whatsNew110ScanListBody =>
      'El yazısı bir listenin fotoğrafını çek, içindekiler hemen listene eklensin.';

  @override
  String get whatsNew110CalendarWidgetsTitle => 'Takvim widget\'ları';

  @override
  String get whatsNew110CalendarWidgetsBody =>
      'Küçük widget\'ta sıradaki tarih, büyük olanında önünüzdeki hafta.';

  @override
  String get whatsNew110WeeklyCheckInTitle => 'Haftalık özet';

  @override
  String get whatsNew110WeeklyCheckInBody =>
      'Her pazar, birlikte geçirdiğiniz haftaya kısa bir bakış.';

  @override
  String get whatsNew110MomentsTitle => 'Küçük teşekkürler ve aylık özet';

  @override
  String get whatsNew110MomentsBody =>
      'Küçük teşekkürler gönder ve birlikte geçirdiğiniz ayın özetine göz at.';

  @override
  String get whatsNew110CalendarFixesTitle => 'Takvim düzeltmeleri';

  @override
  String get whatsNew110CalendarFixesBody =>
      'Etkinlikler seçtiğin tarihi koruyor, geri sayımlar artık doğru gösteriyor.';

  @override
  String get widgetNothingPlanned => 'Planlanan bir şey yok';

  @override
  String get widgetAddDateHint => 'Bir tarih ekle';

  @override
  String get thanksAction => 'Teşekkürler';

  @override
  String get thanksDone => 'Teşekkür edildi';

  @override
  String activityThankedYou(String name, String what) {
    return '$name, $what için sana teşekkür etti';
  }

  @override
  String activityThankedYouPlain(String name) {
    return '$name sana teşekkür etti';
  }

  @override
  String get notifThanks => 'Teşekkürler';

  @override
  String recapTitleTogether(String month) {
    return 'Birlikte geçirdiğiniz $month ayı';
  }

  @override
  String recapTitleSolo(String month) {
    return 'Senin $month ayın';
  }

  @override
  String get recapCardSubtitle => 'Nasıl geçtiğine bakın';

  @override
  String get recapCardSubtitleSolo => 'Nasıl geçtiğine bak';

  @override
  String get recapDismiss => 'Özeti gizle';

  @override
  String get recapIntroBody => 'Sadece ikiniz için bir geri bakış.';

  @override
  String get recapIntroBodySolo => 'Sadece senin için bir geri bakış.';

  @override
  String recapDatesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'takvimde etkinlik',
    );
    return '$_temp0';
  }

  @override
  String recapTickedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'öğe işaretlendi',
    );
    return '$_temp0';
  }

  @override
  String recapListsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'liste tamamlandı',
    );
    return '$_temp0';
  }

  @override
  String get recapSpentTogether => 'birlikte harcandı';

  @override
  String get recapSpent => 'harcandı';

  @override
  String get recapWhereItWent => 'Para nereye gitti';

  @override
  String recapChangeLess(int percent) {
    return 'Önceki aya göre %$percent daha az';
  }

  @override
  String recapChangeMore(int percent) {
    return 'Önceki aya göre %$percent daha fazla';
  }

  @override
  String get recapChangeSame => 'Önceki ayla hemen hemen aynı';

  @override
  String recapGoalAt(String name, int percent) {
    return '$name hedefi %$percent tamam';
  }

  @override
  String recapGoalSaved(String amount) {
    return 'Ay boyunca $amount biriktirildi';
  }

  @override
  String recapGoalReached(String name) {
    return 'Hedefe ulaşıldı: $name';
  }

  @override
  String recapThanksLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'teşekkür paylaşıldı',
    );
    return '$_temp0';
  }

  @override
  String recapHighlightBusiestWeek(String range) {
    return 'En yoğun hafta $range oldu';
  }

  @override
  String recapHighlightTopList(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe',
    );
    return 'En çok işaretlenen: $name ($_temp0)';
  }

  @override
  String get recapYou => 'Sen';

  @override
  String get recapDone => 'Bitti';

  @override
  String get goalCelebrationTitle => 'Hedefe ulaşıldı!';

  @override
  String goalCelebrationBody(String name) {
    return '$name hedefine birlikte ulaştınız.';
  }

  @override
  String goalCelebrationBodySolo(String name) {
    return '$name hedefine ulaştın.';
  }

  @override
  String get goalCelebrationButton => 'Harika';

  @override
  String get checkinCardTitle => 'Birlikte geçen haftanız';

  @override
  String get checkinCardTitleSolo => 'Haftan';

  @override
  String get checkinCardBody =>
      'Geçen haftaya ve gelecek haftaya bak. Sadece iki dakika sürer.';

  @override
  String get checkinCardAction => 'Başla';

  @override
  String get checkinSkip => 'Atla';

  @override
  String get checkinLoadError => 'Haftan hazırlanamadı. Birazdan tekrar dene.';

  @override
  String get checkinSectionGoals => 'Birikim hedefleri';

  @override
  String get checkinWeekHeadline => 'İşte birlikte geçen haftanız';

  @override
  String get checkinWeekHeadlineSolo => 'İşte haftan';

  @override
  String checkinEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etkinlik',
      one: '1 etkinlik',
    );
    return 'Takvimde $_temp0';
  }

  @override
  String checkinMore(int count) {
    return '+$count daha';
  }

  @override
  String checkinTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe işaretlendi',
      one: '1 öğe işaretlendi',
    );
    return '$_temp0';
  }

  @override
  String checkinTickedSplit(int me, int partner, String name) {
    return 'Sen: $me · $name: $partner';
  }

  @override
  String checkinAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni öğe eklendi',
      one: '1 yeni öğe eklendi',
    );
    return '$_temp0';
  }

  @override
  String checkinMoneyHeadline(String amount) {
    return 'Bu hafta $amount harcandı';
  }

  @override
  String checkinMoneyExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count harcamada',
      one: '1 harcamada',
    );
    return '$_temp0';
  }

  @override
  String checkinMoneyTop(String category, String amount) {
    return 'En büyük kategori: $category ($amount)';
  }

  @override
  String checkinBudgetLeft(String amount, String month, String perDay) {
    return '$month ayının geri kalanı için $amount kaldı, günde ≈ $perDay';
  }

  @override
  String checkinBudgetLeftOnly(String amount, String month) {
    return '$month ayının geri kalanı için $amount kaldı';
  }

  @override
  String checkinBudgetOver(String amount, String month) {
    return '$month ayı limiti $amount aşıldı';
  }

  @override
  String checkinBudgetUsedUp(String month) {
    return '$month ayı limiti doldu';
  }

  @override
  String get checkinGoalsHeadline => 'Hedeflerin nasıl gidiyor';

  @override
  String checkinGoalDelta(String amount) {
    return 'Bu hafta $amount';
  }

  @override
  String checkinGoalProgress(int percent) {
    return '%$percent tamamlandı';
  }

  @override
  String get checkinGoalReached => 'Hedefe ulaşıldı';

  @override
  String get checkinGoalCrossed => 'Bu hafta ulaşıldı';

  @override
  String get checkinAheadHeadline => 'Gelecek haftaya bir bakış';

  @override
  String get checkinAheadEvents => 'Etkinlikler';

  @override
  String get checkinAheadPayments => 'Yaklaşan ödemeler';

  @override
  String get checkinAheadItems => 'Son tarihi olan öğeler';

  @override
  String get checkinQuietTitle => 'Sakin bir hafta';

  @override
  String get checkinQuietBody =>
      'Anlatacak pek bir şey yok, ve bu gayet güzel. Sakinliğin tadını çıkar.';

  @override
  String get checkinDoneTitle => 'Her şey tamam';

  @override
  String get checkinDoneBody => 'Gelecek pazar görüşürüz.';

  @override
  String get checkinNotificationTitle => 'Birlikte geçen haftanız hazır';

  @override
  String get checkinNotificationTitleSolo => 'Haftan hazır';

  @override
  String get checkinNotificationBody =>
      'İki dakikanı ayırıp geriye ve ileriye bak.';

  @override
  String get notifWeeklyCheckin => 'Pazar günleri haftalık özet';

  @override
  String get plusBenefitScan => 'Fişleri ve listeleri tarama';

  @override
  String get plusBenefitReceipts => 'Fiş arşivi ve garanti hatırlatıcıları';

  @override
  String get scanReceiptAction => 'Fişi tara';

  @override
  String get scanListAction => 'Listeyi tara';

  @override
  String get scanReading => 'Okunuyor…';

  @override
  String get scanReceiptFilledBoth =>
      'Tutar ve tarih fişten dolduruldu. Kaydetmeden önce kontrol et.';

  @override
  String get scanReceiptFilledAmount =>
      'Tutar fişten dolduruldu. Kaydetmeden önce kontrol et.';

  @override
  String get scanReceiptNoTotal =>
      'Fişte toplam tutarı bulamadık. Kendin gir; fotoğraf harcamayla birlikte saklanır.';

  @override
  String get scanListNoItems =>
      'Fotoğrafta hiç öğe bulamadık. Daha net bir fotoğraf dene.';

  @override
  String get scanListReviewTitle => 'Bulunan öğeler';

  @override
  String get scanListReviewHint =>
      'Düzenle ya da ihtiyacın olmayanların işaretini kaldır.';

  @override
  String scanListAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe ekle',
      one: '1 öğe ekle',
    );
    return '$_temp0';
  }

  @override
  String get scanFeedbackQuestion => 'Tarama doğru mu?';

  @override
  String get scanFeedbackThanks => 'Bildirdiğin için teşekkürler!';

  @override
  String get scanFeedbackGood => 'Evet, doğru';

  @override
  String get scanFeedbackBad => 'Hayır, yanlış';

  @override
  String get scanFeedbackAddComment => 'Yorum ekle';

  @override
  String get scanFeedbackEditComment => 'Yorumu düzenle';

  @override
  String get scanFeedbackCommentTitle => 'Biraz daha anlat';

  @override
  String get scanFeedbackCommentHint =>
      'Ne doğru ne yanlıştı? Mağaza, el yazısı, dil…';

  @override
  String get scanFeedbackSend => 'Gönder';

  @override
  String get receiptAttachFailed =>
      'Kaydedildi, ancak fiş fotoğrafı eklenemedi.';

  @override
  String get receiptPhotoLoadFailed =>
      'Bu fotoğraf yüklenemedi. Bağlantını kontrol edip tekrar dene.';

  @override
  String get receiptsTitle => 'Fişler';

  @override
  String get receiptsSearchHint => 'Fişlerde ara';

  @override
  String get receiptsAllMonths => 'Tüm aylar';

  @override
  String get receiptsMonthPickerTitle => 'Aya göre filtrele';

  @override
  String get receiptsEmptyTitle => 'Henüz fiş yok';

  @override
  String get receiptsEmptyBody =>
      'Harcamalara eklediğin veya fiş tarayarak çektiğin fotoğraflar burada görünür.';

  @override
  String get receiptsFilteredEmptyTitle => 'Eşleşen fiş yok';

  @override
  String get receiptsFilteredEmptyBody =>
      'Aramayı veya filtreleri temizlemeyi dene.';

  @override
  String get receiptsClearFilters => 'Filtreleri temizle';

  @override
  String get receiptsOpenExpense => 'Harcamayı aç';

  @override
  String get warrantiesTitle => 'Garantiler';

  @override
  String allWarrantiesRow(int count) {
    return 'Tüm garantiler ($count)';
  }

  @override
  String get allWarrantiesTitle => 'Tüm garantiler';

  @override
  String get warrantiesActiveSection => 'Aktif';

  @override
  String get warrantiesExpiredSection => 'Süresi dolmuş';

  @override
  String get warrantyEndsToday => 'Bugün bitiyor';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün kaldı',
      one: '1 gün kaldı',
    );
    return '$_temp0';
  }

  @override
  String warrantyMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ay kaldı',
      one: '1 ay kaldı',
    );
    return '$_temp0';
  }

  @override
  String warrantyYearsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yıl kaldı',
      one: '1 yıl kaldı',
    );
    return '$_temp0';
  }

  @override
  String get warrantyExpired => 'Süresi doldu';

  @override
  String get warrantyChip => 'Garanti';

  @override
  String warrantyUntil(String date) {
    return '$date tarihine kadar garanti';
  }

  @override
  String get warrantyPickerTitle => 'Garanti';

  @override
  String get warrantyPreset1Year => '1 yıl';

  @override
  String get warrantyPreset2Years => '2 yıl';

  @override
  String get warrantyPreset3Years => '3 yıl';

  @override
  String get warrantyPickDate => 'Tarih seç';

  @override
  String get warrantyRemove => 'Garantiyi kaldır';

  @override
  String get warrantyNotificationTitle => 'Garanti yakında bitiyor';

  @override
  String warrantyNotificationBody(String title, String date) {
    return '$title garantisi $date tarihinde bitiyor';
  }

  @override
  String get categoryActionRename => 'Yeniden adlandır';

  @override
  String get categoryActionSetBudget => 'Aylık bütçe belirle';

  @override
  String get categoryActionEditBudget => 'Aylık bütçeyi düzenle';

  @override
  String get categoryActionDelete => 'Sil';

  @override
  String categoryBudgetSheetTitle(String category) {
    return '$category bütçesi';
  }

  @override
  String get categoryBudgetRemove => 'Bütçeyi kaldır';

  @override
  String get categoryBudgetsTitle => 'Kategori bütçeleri';

  @override
  String get categoryBudgetsSeeAll => 'Tümünü gör';

  @override
  String categoryBudgetPreviewLeft(String category, String amount) {
    return '$category: bu ay $amount kaldı';
  }

  @override
  String categoryBudgetPreviewLeftAfter(String category, String amount) {
    return '$category: bundan sonra $amount kalacak';
  }

  @override
  String categoryBudgetPreviewOver(String category, String amount) {
    return '$category: $amount aşıldı';
  }

  @override
  String get categoryBudgetAlertTitle => 'Bütçe uyarısı';

  @override
  String categoryBudgetAlert80(String category) {
    return '$category: bu ayki bütçenin %80\'i kullanıldı';
  }

  @override
  String categoryBudgetAlert100(String category) {
    return '$category: bu ayki bütçenin %100\'üne ulaşıldı';
  }

  @override
  String get notifBudgetAlerts => 'Bütçe uyarıları';

  @override
  String get trendsTitle => 'Eğilimler';

  @override
  String get trendsRange6 => '6 ay';

  @override
  String get trendsRange12 => '12 ay';

  @override
  String get trendsAllCategories => 'Tümü';

  @override
  String trendsMoreThanAverage(String amount, int months) {
    return '$months aylık ortalamanızdan $amount daha fazla';
  }

  @override
  String trendsLessThanAverage(String amount, int months) {
    return '$months aylık ortalamanızdan $amount daha az';
  }

  @override
  String trendsSameAsAverage(int months) {
    return 'Tam $months aylık ortalamanızda';
  }

  @override
  String trendsAverageLabel(String amount) {
    return 'Ort. $amount';
  }

  @override
  String trendsEmptyCaption(int months) {
    return 'Son $months ayda harcama yok';
  }

  @override
  String trendsBarSemantics(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get exportTransactionsAction => 'İşlemleri dışa aktar';

  @override
  String get exportRangeThisMonth => 'Bu ay';

  @override
  String get exportRangeLast3Months => 'Son 3 ay';

  @override
  String get exportRangeThisYear => 'Bu yıl';

  @override
  String get exportRangeEverything => 'Tümü';

  @override
  String get exportFailed =>
      'Dışa aktarma dosyası oluşturulamadı. Tekrar dene.';

  @override
  String get csvColDate => 'Tarih';

  @override
  String get csvColType => 'Tür';

  @override
  String get csvColCategory => 'Kategori';

  @override
  String get csvColNote => 'Başlık / Not';

  @override
  String get csvColAmount => 'Tutar';

  @override
  String get csvColCurrency => 'Para birimi';

  @override
  String get csvColPaidBy => 'Ödeyen';

  @override
  String get csvColFund => 'Birikim';

  @override
  String get csvColReceipt => 'Fiş';

  @override
  String get csvColWarrantyUntil => 'Garanti bitişi';

  @override
  String get csvTypeExpense => 'Harcama';

  @override
  String get csvTypeIncome => 'Gelir';

  @override
  String get csvTypeFundDeposit => 'Birikime yatırma';

  @override
  String get csvTypeFundWithdrawal => 'Birikimden çekme';

  @override
  String get csvYes => 'Evet';

  @override
  String get csvNo => 'Hayır';

  @override
  String get trendsTooNewCaption => 'Eğilimin aylar geçtikçe dolacak';

  @override
  String get phoneExportNewCalendarNotGoogle =>
      'Google Takvim\'de görünmez. Orada görmek için aşağıdan bir Google takvimi seç.';

  @override
  String phoneExportNotInGoogle(String name) {
    return 'Oboje etkinlikleri Google Takvim\'in göstermediği “$name” takvimine gidiyor. Orada da görmek için bir Google takvimi kullan.';
  }

  @override
  String get phoneExportMoveToGoogle => 'Google takvimi kullan';

  @override
  String get calendarSyncTooltip => 'Takviminle eşitle';

  @override
  String get calendarSyncSheetTitle => 'Takvim eşitleme';

  @override
  String get calendarSyncSheetHint =>
      'Telefonundaki takvimleri Oboje\'de göster ve Oboje etkinliklerini bu telefondaki Google, iCloud veya başka bir takvime ekle. Orada yapılan değişiklikler Oboje\'ye geri gelir.';
}
