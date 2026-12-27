// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Oboje';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabLists => 'Listas';

  @override
  String get tabFinance => 'Dinero';

  @override
  String get tabCalendar => 'Calendario';

  @override
  String get emptyHomeTitle => 'Todo listo';

  @override
  String get emptyHomeBody =>
      'Añade una lista, un gasto o una fecha con el botón +.';

  @override
  String get quickAddTitle => 'Añadir';

  @override
  String get quickAddExpense => 'Gasto';

  @override
  String get quickAddExpenseHint => 'Importe, categoría, quién pagó';

  @override
  String get quickAddListItem => 'Elemento de lista';

  @override
  String get quickAddListItemHint => 'En cualquiera de tus listas';

  @override
  String get quickAddEvent => 'Evento';

  @override
  String get quickAddEventHint => 'Fecha, hora, fijar opcional';

  @override
  String get emptyListsTitle => 'Aún no hay listas';

  @override
  String get emptyListsBody =>
      'Crea una y aparecerá también en el móvil de la otra persona.';

  @override
  String get emptyListsBodySolo => 'Crea una y empieza a tachar cosas.';

  @override
  String get emptyListsAction => 'Nueva lista';

  @override
  String get listsTitle => 'Listas';

  @override
  String get newList => 'Nueva lista';

  @override
  String get listName => 'Nombre de la lista';

  @override
  String get listTypeLabel => 'Tipo';

  @override
  String get listTypeSimple => 'Simple';

  @override
  String get listTypeSimpleHint => 'Lista rápida';

  @override
  String get listTypeComplex => 'Completa';

  @override
  String get listTypeComplexHint => 'Notas, fotos, coste, fechas límite';

  @override
  String get templateStartFrom => 'Empezar con una plantilla';

  @override
  String templateItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get templateGroceries => 'Compra semanal';

  @override
  String get templateGroceriesItems =>
      'Leche|Pan|Huevos|Fruta|Verdura|Café|Pasta|Queso|Papel higiénico';

  @override
  String get templateTrip => 'Maleta de viaje';

  @override
  String get templateTripItems =>
      'Pasaportes|Cargadores|Cepillos de dientes|Medicinas|Gafas de sol|Bañadores|Adaptador de enchufe|Algo para picar en el camino|Algo para leer';

  @override
  String get templateHosting => 'Cena con invitados';

  @override
  String get templateHostingItems =>
      'Planear el menú|Bebidas|Aperitivos|Hielo|Ordenar el salón|Sillas extra|Lista de música|Velas';

  @override
  String get templateGifts => 'Ideas de regalo';

  @override
  String get templateGiftsItems =>
      'Un libro que le encante|Entradas para un concierto o el teatro|Algo cómodo para vestir|Un día de excursión juntos|Algo para la casa|Una tarjeta escrita a mano';

  @override
  String get templateMoving => 'Mudanza';

  @override
  String get templateMovingItems =>
      'Reservar la mudanza|Cajas y cinta|Etiquetar cada caja|Cambiar la dirección|Trasladar internet|Leer los contadores|Limpiar el piso antiguo|Devolver las llaves';

  @override
  String get templateCleaning => 'Limpieza a fondo';

  @override
  String get templateCleaningItems =>
      'Ventanas|Nevera|Horno|Armarios|Debajo de las camas|Balcón|Cortinas|Azulejos del baño';

  @override
  String get create => 'Crear';

  @override
  String itemsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendientes',
      many: '$count pendientes',
      one: '1 pendiente',
      zero: 'Todo listo',
    );
    return '$_temp0';
  }

  @override
  String itemsDone(int done, int total) {
    return '$done de $total completados';
  }

  @override
  String estimatedSuffix(String amount) {
    return '$amount est.';
  }

  @override
  String get listDeleted => 'Lista eliminada';

  @override
  String get undo => 'Deshacer';

  @override
  String get addItem => 'Añadir elemento';

  @override
  String get doneSection => 'Completados';

  @override
  String sharedWith(String name) {
    return 'compartida con $name';
  }

  @override
  String get sharedWithPartner => 'compartida con la otra persona';

  @override
  String get renameList => 'Cambiar nombre';

  @override
  String get deleteList => 'Eliminar lista';

  @override
  String deleteListConfirm(String name) {
    return '¿Eliminar \"$name\"? No se puede deshacer.';
  }

  @override
  String get itemDeleted => 'Elemento eliminado';

  @override
  String get photos => 'Fotos';

  @override
  String get addPhoto => 'Añadir foto';

  @override
  String get takePhoto => 'Hacer foto';

  @override
  String get chooseFromLibrary => 'Elegir de la galería';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String dueLabel(String date) {
    return 'para el $date';
  }

  @override
  String get emptyFinanceTitle => 'Sin gastos este mes';

  @override
  String get emptyFinanceBody => 'Toca + para añadir uno en tres segundos.';

  @override
  String get emptyFinanceAction => 'Añadir gasto';

  @override
  String get emptyCalendarTitle => 'Nada planeado';

  @override
  String get emptyCalendarBody => 'Añade una fecha que ambos deban recordar.';

  @override
  String get emptyCalendarBodySolo => 'Añade una fecha que quieras recordar.';

  @override
  String get emptyCalendarAction => 'Nuevo evento';

  @override
  String get syncWaiting => 'Esperando para sincronizar';

  @override
  String get syncError =>
      'No se pudieron guardar algunos cambios. Seguiremos intentándolo.';

  @override
  String get offlineBar =>
      'Sin conexión · los cambios se sincronizarán después';

  @override
  String get welcomeTagline =>
      'Productividad para dos. Listas, dinero y planes en un solo sitio.';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get continueWithEmail => 'Continuar con correo';

  @override
  String get termsCaptionLead => 'Al continuar aceptas los ';

  @override
  String get termsCaptionTerms => 'Términos';

  @override
  String get termsCaptionJoin => ' y la ';

  @override
  String get termsCaptionPrivacy => 'Política de privacidad';

  @override
  String get termsCaptionEnd => '.';

  @override
  String get legalLinkFailed =>
      'No se pudo abrir la página. Inténtalo de nuevo.';

  @override
  String get emailAuthTitle => 'Correo';

  @override
  String get emailAuthSubtitle =>
      'Inicia sesión o crea una cuenta para los dos.';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get signUp => 'Registrarse';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get emailHint => 'Correo electrónico';

  @override
  String get passwordHint => 'Contraseña';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get resetEmailSent => 'Revisa tu bandeja de entrada.';

  @override
  String get invalidEmail => 'Introduce un correo válido';

  @override
  String get passwordTooShort =>
      'La contraseña debe tener al menos 8 caracteres';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get profileSetupTitle => 'Configura tu perfil';

  @override
  String get profileSetupNameHint => 'Tu nombre';

  @override
  String get profilePhotoChange => 'Cambiar foto';

  @override
  String get profilePhotoRemove => 'Quitar foto';

  @override
  String get profileNameRequired => 'Introduce tu nombre';

  @override
  String get genericError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get pairingTitle => 'Invita a alguien';

  @override
  String get pairingInviteSubtitle =>
      'Comparte este código con quien quieras invitar. Cuando lo introduzca, los dos veréis todo lo que hay aquí. Vale 24 horas.';

  @override
  String pairingExpiresCaption(String date) {
    return 'Caduca $date';
  }

  @override
  String get pairingNewCode => 'Caducado. Obtén un código nuevo';

  @override
  String get pairingShareInvite => 'Compartir invitación';

  @override
  String get pairingCopyCode => 'Copiar código';

  @override
  String pairingInviteMessage(String appName, String code) {
    return '¡Únete a mí en $appName! Descarga la app aquí: https://oboje.app/get\nLuego elige \"Tengo un código\" e introduce $code.';
  }

  @override
  String get pairingCodeCopied => 'Código copiado';

  @override
  String get pairingHaveCode => 'Tengo un código';

  @override
  String get pairingShowMyCode => 'Mostrar mi código';

  @override
  String get pairingContinueSolo => 'Continuar por mi cuenta';

  @override
  String get pairingCurrencyPickerTitle => 'Elegir moneda';

  @override
  String get currencyPickerSearchHint => 'Buscar por código, nombre o símbolo';

  @override
  String get currencyPickerCommon => 'Habituales';

  @override
  String get currencyPickerAll => 'Todas las monedas';

  @override
  String get currencyPickerNoResults => 'No se encontró ninguna moneda';

  @override
  String get pairingEnterSubtitle =>
      'Introduce el código de 6 caracteres que te han compartido.';

  @override
  String get pairingConnect => 'Conectar';

  @override
  String get pairingInvalidCode => 'Ese código no es válido';

  @override
  String get pairingExpired => 'Ese código ha caducado';

  @override
  String get pairingOwnCode => 'Ese es tu propio código';

  @override
  String get pairingAlreadyPaired => 'Ya tienes una conexión activa';

  @override
  String get pairingCurrencyMismatch =>
      'Tu espacio y el de la otra persona usan monedas distintas, así que tu dinero no puede pasar. Puedes empezar de cero.';

  @override
  String get pairingSyncIncomplete =>
      'Aún no se pudieron enviar tus cambios. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get pairingUnknownError => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get guestStart => 'Empezar sin cuenta';

  @override
  String get guestOrSignIn => 'o inicia sesión';

  @override
  String get guestAccountTitle => 'Crea tu cuenta';

  @override
  String get guestAccountBodyInvite =>
      'Necesitas una cuenta para invitar a alguien. Tus listas, dinero y fechas van contigo.';

  @override
  String get guestAccountBodyPlus =>
      'Necesitas una cuenta para Oboje Plus. Tus listas, dinero y fechas van contigo.';

  @override
  String get guestAccountBodySettings =>
      'Tus listas, dinero y fechas van contigo y siguen a salvo si pierdes este móvil.';

  @override
  String get guestDataTitle => '¿Añadir lo que anotaste en este móvil?';

  @override
  String get guestDataBody =>
      'Esta cuenta ya tiene un espacio. Podemos añadirle tus listas, tu dinero y tus fechas. Todas las personas del espacio lo verán.';

  @override
  String guestDataMoneyStays(String currency) {
    return 'Tus gastos e ingresos no se pueden añadir porque ese espacio usa $currency. Se eliminarán.';
  }

  @override
  String get guestDataBring => 'Añadirlo';

  @override
  String get guestDataLeave => 'Eliminarlo';

  @override
  String get guestDataLeaveConfirmBody =>
      'Se eliminará lo que anotaste en este móvil antes de iniciar sesión. No se puede deshacer.';

  @override
  String get settingsGuestTitle => 'Aún no tienes cuenta';

  @override
  String get settingsGuestHint =>
      'Todo está solo en este móvil. Crea una cuenta para guardarlo a salvo y compartirlo.';

  @override
  String get settingsGuestAccount => 'Crear cuenta o iniciar sesión';

  @override
  String get settingsGuestErase => 'Eliminar todo de este móvil';

  @override
  String get settingsGuestEraseTitle => '¿Eliminar todo?';

  @override
  String get settingsGuestEraseBody =>
      'Tus listas, dinero y fechas se eliminarán de este móvil. No hay copia en ningún otro sitio.';

  @override
  String get settingsGuestEraseConfirm => 'Eliminar';

  @override
  String get bringDataTitle =>
      '¿Llevar tus listas, dinero y fechas al espacio compartido?';

  @override
  String get bringDataBody =>
      'Todo lo que añadiste por tu cuenta pasa al espacio compartido y los dos lo veréis. O empieza de cero: tus listas, tu dinero y tus fechas se guardan aparte y vuelven si alguna vez te desvinculas.';

  @override
  String get bringDataBring => 'Llevarlo';

  @override
  String get bringDataFresh => 'Empezar de cero';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsProfileSection => 'PERFIL';

  @override
  String get settingsPartnerSection => 'COMPARTIR';

  @override
  String get settingsInvitePartner => 'Invita a alguien';

  @override
  String get settingsInvitePartnerHint =>
      'Comparte un código para planear juntos';

  @override
  String get settingsPartnershipSection => 'VÍNCULO';

  @override
  String get settingsSpaceSection => 'TU ESPACIO';

  @override
  String get settingsAccountSection => 'CUENTA';

  @override
  String get settingsAppearanceSection => 'APARIENCIA';

  @override
  String get settingsLegalSection => 'LEGAL';

  @override
  String get settingsTerms => 'Términos de uso';

  @override
  String get settingsPrivacy => 'Política de privacidad';

  @override
  String get settingsAnalytics => 'Compartir datos de uso anónimos';

  @override
  String get settingsAnalyticsHint =>
      'Nos ayuda a ver qué funciones se usan. Sin anuncios, nada de lo que escribes y sin ID del dispositivo.';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsHaptics => 'Vibración háptica';

  @override
  String get settingsPhoneCalendars => 'Calendarios del móvil';

  @override
  String get settingsPhoneCalendarsHint =>
      'Muestra los eventos de los calendarios de tu móvil junto a los compartidos. Se quedan en este móvil y nunca se comparten.';

  @override
  String get settingsPhoneCalendarsDenied =>
      'Oboje no puede ver tus calendarios. Puedes permitirlo en los ajustes del móvil cuando quieras.';

  @override
  String get settingsPhoneCalendarsOpenSettings => 'Abrir ajustes';

  @override
  String get settingsPhoneCalendarsPick => 'Calendarios que mostrar';

  @override
  String get settingsPhoneCalendarsNone =>
      'No se encontraron calendarios en este móvil.';

  @override
  String get phoneExport => 'Añadir los eventos de Oboje a mi calendario';

  @override
  String get phoneExportHint =>
      'Tus eventos aparecen en el calendario de tu móvil y se mantienen sincronizados en ambos sentidos.';

  @override
  String get phoneExportExplainerTitle =>
      'Tus eventos de Oboje, en tu calendario';

  @override
  String get phoneExportExplainerShared =>
      'Oboje añade vuestros eventos compartidos, y los tuyos de «Solo yo», a un calendario de este móvil. Los eventos «Solo yo» de la otra persona siguen siendo privados.';

  @override
  String get phoneExportExplainerBothWays =>
      'Cambia allí el título, la hora o el lugar y Oboje lo actualiza para los dos. Si borras uno allí, también se borra en Oboje, con un momento para deshacerlo.';

  @override
  String get phoneExportExplainerOff =>
      'Desactívalo cuando quieras y Oboje quitará sus eventos de tu calendario.';

  @override
  String get phoneExportContinue => 'Continuar';

  @override
  String get phoneExportPickTitle => 'Elige un calendario';

  @override
  String get phoneExportNewCalendar => 'Nuevo calendario «Oboje»';

  @override
  String get phoneExportNewCalendarHint =>
      'Mantiene juntos los eventos de Oboje';

  @override
  String get phoneExportNewCalendarLocal => 'Solo en este móvil';

  @override
  String get phoneExportUseCalendar => 'Usar este calendario';

  @override
  String get phoneExportCreateFailed =>
      'Este móvil no pudo crear un calendario nuevo. Elige uno de los tuyos.';

  @override
  String get phoneExportUnavailable =>
      'Ese calendario no admite eventos nuevos. Elige otro.';

  @override
  String get phoneExportAccountLocal => 'En este móvil';

  @override
  String get phoneExportAccountOther => 'Otros';

  @override
  String phoneExportStatus(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
    );
    return 'Calendario: $name · $_temp0';
  }

  @override
  String phoneExportSynced(String time) {
    return 'sincronizado $time';
  }

  @override
  String get phoneExportSyncing => 'Sincronizando…';

  @override
  String get phoneExportSyncNow => 'Sincronizar ahora';

  @override
  String get phoneExportChangeHint => 'Elegir otro calendario';

  @override
  String get phoneExportPausedMassDelete =>
      'En pausa: muchos eventos de Oboje desaparecieron de tu calendario a la vez. No se ha borrado nada en Oboje.';

  @override
  String get phoneExportPausedCalendarMissing =>
      'En pausa: el calendario que usaba Oboje ya no existe. Elige otro para continuar.';

  @override
  String get phoneExportPausedPermission =>
      'En pausa: Oboje ya no puede acceder a tu calendario.';

  @override
  String get phoneExportResume => 'Volver a añadirlos';

  @override
  String get phoneExportChooseCalendar => 'Elegir un calendario';

  @override
  String get phoneExportAllowAccess => 'Permitir acceso';

  @override
  String get phoneExportPlusLapsed =>
      'Esperando a Plus. Tus eventos se quedan en tu calendario tal como están.';

  @override
  String get phoneExportNeedsAccess =>
      'Oboje necesita acceso completo a tus calendarios para añadir eventos. Puedes permitirlo en los ajustes del móvil.';

  @override
  String get phoneExportRemoved =>
      'Los eventos de Oboje se han quitado de tu calendario.';

  @override
  String phoneExportDeletedInPhone(String title) {
    return '«$title» se borró en el calendario de tu móvil';
  }

  @override
  String get phoneExportBannerTitle => 'Sincronización del calendario en pausa';

  @override
  String get phoneExportBannerReview => 'Revisar';

  @override
  String get fromYourPhone => 'De tu móvil';

  @override
  String get deviceEventOpen => 'Abrir en Calendario';

  @override
  String get deviceEventNoTitle => '(Sin título)';

  @override
  String get deviceEventReadOnlyNote =>
      'Solo tú puedes verlo. Edítalo en la app Calendario.';

  @override
  String get settingsDisconnect => 'Desvincular';

  @override
  String settingsDisconnectConfirmTitle(String name) {
    return '¿Desvincularte de $name?';
  }

  @override
  String get settingsDisconnectConfirmBody =>
      'Las listas, gastos y eventos compartidos se quedan atrás y ya no se mostrarán a ninguno de los dos. Cada uno volverá a su propio espacio.';

  @override
  String get settingsCancel => 'Cancelar';

  @override
  String settingsConnectedSince(String date) {
    return 'Conexión activa desde $date';
  }

  @override
  String get settingsCurrencyLabel => 'Moneda';

  @override
  String get settingsSignOut => 'Cerrar sesión';

  @override
  String get settingsSignOutUnsyncedTitle =>
      '¿Cerrar sesión con cambios sin sincronizar?';

  @override
  String settingsSignOutUnsyncedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count cambios no se han sincronizado y se perderán si cierras sesión.',
      many:
          '$count cambios no se han sincronizado y se perderán si cierras sesión.',
      one: '1 cambio no se ha sincronizado y se perderá si cierras sesión.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSignOutAnyway => 'Cerrar sesión igualmente';

  @override
  String get settingsDeleteAccount => 'Eliminar cuenta';

  @override
  String get settingsDeleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String settingsDeleteAccountBody(String appName) {
    return 'Esto elimina de forma permanente tu cuenta de $appName y tu perfil, y cierra sesión en todos tus dispositivos. No se puede deshacer.\n\nLa otra persona se queda con el espacio que compartíais, con todas sus listas, dinero y fechas, como suyo. Lo que era solo tuyo se borra.\n\nLos cambios que aún no se hayan sincronizado podrían perderse.';
  }

  @override
  String settingsDeleteAccountBodySolo(String appName) {
    return 'Esto elimina de forma permanente tu cuenta de $appName y tu perfil, y cierra sesión en todos tus dispositivos. No se puede deshacer.\n\nTus listas, gastos, eventos y archivos adjuntos se eliminan en un plazo de 30 días.\n\nLos cambios que aún no se hayan sincronizado podrían perderse.';
  }

  @override
  String settingsDeleteAccountTypeHint(String phrase) {
    return 'Escribe $phrase para confirmar';
  }

  @override
  String get settingsDeleteAccountPhrase => 'ELIMINAR';

  @override
  String get settingsDeleteAccountConfirm => 'Eliminar mi cuenta';

  @override
  String get settingsDeleteAccountOffline =>
      'No tienes conexión. Conéctate a internet para eliminar tu cuenta. No se eliminó nada.';

  @override
  String get settingsDeleteAccountFailed =>
      'No pudimos eliminar tu cuenta. No se eliminó nada. Inténtalo de nuevo.';

  @override
  String settingsVersion(String version) {
    return 'Oboje $version';
  }

  @override
  String get description => 'Descripción';

  @override
  String get descriptionHint => 'Añade notas, talla, color…';

  @override
  String get link => 'Enlace';

  @override
  String get linkHint => 'Pega un enlace';

  @override
  String get copied => 'Copiado';

  @override
  String get dueDate => 'Fecha límite';

  @override
  String get noDueDate => 'Sin fecha límite';

  @override
  String get estimatedCost => 'Coste estimado';

  @override
  String get assignedTo => 'Asignado a';

  @override
  String get assigneeMe => 'Tú';

  @override
  String get assigneePartner => 'La otra persona';

  @override
  String get formerPartner => 'Persona desconectada';

  @override
  String get assigneeNobody => 'Nadie';

  @override
  String get markPurchased => 'Marcar como comprado';

  @override
  String get purchased => 'Comprado';

  @override
  String get undoPurchase => 'Deshacer';

  @override
  String get purchasedSnack => 'Añadido a tus compras';

  @override
  String get addExpense => 'Añadir gasto';

  @override
  String get save => 'Guardar';

  @override
  String get quickAddItemTitle => 'Añadir elemento';

  @override
  String get add => 'Añadir';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get createListFirst => 'Crea una lista primero';

  @override
  String itemAddedTo(String list) {
    return 'Añadido a $list';
  }

  @override
  String get addTransactionTitle => 'Añadir movimiento';

  @override
  String get addIncome => 'Añadir ingreso';

  @override
  String get addToFund => 'Añadir al fondo';

  @override
  String get withdrawFromFund => 'Retirar';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get closeLabel => 'Cerrar';

  @override
  String get deleteTransactionAction => 'Eliminar movimiento';

  @override
  String get deleteTransactionConfirmTitle => '¿Eliminar este movimiento?';

  @override
  String get deleteTransactionConfirmBody => 'Se eliminará para los dos.';

  @override
  String get discardExpenseTitle => '¿Descartar este gasto?';

  @override
  String get discardEntryTitle => '¿Descartar este registro?';

  @override
  String get discardEventTitle => '¿Descartar este evento?';

  @override
  String get discardEntryBody => 'Se perderá lo que hayas escrito.';

  @override
  String get discardAction => 'Descartar';

  @override
  String get keepEditingAction => 'Seguir editando';

  @override
  String get numpadDecimal => 'Separador decimal';

  @override
  String get titleFieldHint => '¿Para qué?';

  @override
  String chipPaidBy(String name) {
    return 'Pagó $name';
  }

  @override
  String get chipPaidByYou => 'Pagado por ti';

  @override
  String get paidByYou => 'pagado por ti';

  @override
  String get chipDateYesterday => 'Ayer';

  @override
  String get chipDatePick => 'Elegir fecha';

  @override
  String get chipDone => 'Listo';

  @override
  String get chipPaidByTitle => 'Pagado por';

  @override
  String get chipDateTitle => 'Fecha';

  @override
  String get chipCategoryTitle => 'Categoría';

  @override
  String get chipFundTitle => 'Fondo';

  @override
  String amountSemanticsEmpty(String currency) {
    return 'Importe, cero $currency';
  }

  @override
  String amountSemanticsWhole(int whole, String currency) {
    return 'Importe, $whole $currency';
  }

  @override
  String amountSemanticsFraction(
    int whole,
    String currency,
    int fraction,
    String unit,
  ) {
    return 'Importe, $whole $currency con $fraction $unit';
  }

  @override
  String get fractionUnitCents => 'céntimos';

  @override
  String get fractionUnitThousandths => 'milésimas';

  @override
  String get typeExpense => 'Gasto';

  @override
  String get typeIncome => 'Ingreso';

  @override
  String get typeFund => 'Fondo';

  @override
  String get payerMe => 'Tú';

  @override
  String get payerShared => 'Compartido';

  @override
  String get today => 'Hoy';

  @override
  String get note => 'Nota';

  @override
  String get noteHint => 'Añade una nota';

  @override
  String get receipt => 'Recibo';

  @override
  String get addReceipt => 'Añadir recibo';

  @override
  String get hasReceipt => 'Con recibo';

  @override
  String get chooseCategory => 'Elige una categoría';

  @override
  String get chooseFund => 'Elige un fondo';

  @override
  String get transactionSaved => 'Movimiento guardado';

  @override
  String get editTransactionTitle => 'Editar movimiento';

  @override
  String get transactionDeleted => 'Movimiento eliminado';

  @override
  String get financeTitle => 'Dinero';

  @override
  String monthSpend(String month) {
    return 'GASTO DE $month';
  }

  @override
  String get segmentTransactions => 'Movimientos';

  @override
  String get segmentFunds => 'Fondos';

  @override
  String get filterAll => 'Todos';

  @override
  String get todayLabel => 'HOY';

  @override
  String get yesterdayLabel => 'AYER';

  @override
  String paidBy(String name) {
    return 'pagó $name';
  }

  @override
  String get newFund => 'Nuevo fondo';

  @override
  String get editFund => 'Editar fondo';

  @override
  String get deleteFund => 'Eliminar fondo';

  @override
  String get fundNotEmpty =>
      'Retira el saldo hasta dejarlo en cero antes de eliminar este fondo.';

  @override
  String get fundInUse => 'Este fondo se usa en una regla recurrente';

  @override
  String get insufficientFunds => 'No hay suficiente en este fondo.';

  @override
  String availableBalance(String amount) {
    return 'Disponible: $amount';
  }

  @override
  String get fundName => 'Nombre del fondo';

  @override
  String get fundTarget => 'Importe objetivo';

  @override
  String get fundDeadlineLabel => 'Fecha límite';

  @override
  String get fundGoalTitle => 'Meta';

  @override
  String get fundGoalOptional => 'Opcional';

  @override
  String get fundIconTitle => 'Icono';

  @override
  String get fundByTitle => 'Para';

  @override
  String get fundClear => 'Quitar';

  @override
  String fundSaveMonthly(String amount, String month) {
    return 'Ahorra $amount al mes para lograrlo en $month';
  }

  @override
  String get fundDatePassed => 'La fecha objetivo ya pasó';

  @override
  String fundDeadline(String date) {
    return 'hasta $date';
  }

  @override
  String fundOf(String current, String target) {
    return '$current de $target';
  }

  @override
  String get goalReached => 'Meta alcanzada';

  @override
  String toGo(String amount) {
    return 'Faltan $amount';
  }

  @override
  String get fundBalanceLabel => 'SALDO';

  @override
  String get deposit => 'Ingresar';

  @override
  String get withdraw => 'Retirar';

  @override
  String get history => 'Historial';

  @override
  String get emptyFundsTitle => 'Aún no hay fondos';

  @override
  String get emptyFundsBody =>
      'Crea uno para empezar a ahorrar juntos para algo.';

  @override
  String get emptyFundsBodySolo => 'Crea uno para empezar a ahorrar para algo.';

  @override
  String get recurringTitle => 'Recurrentes';

  @override
  String get newRecurring => 'Nuevo recurrente';

  @override
  String get editRecurring => 'Editar recurrente';

  @override
  String get frequencyWeekly => 'Semanal';

  @override
  String get frequencyMonthly => 'Mensual';

  @override
  String get frequencyYearly => 'Anual';

  @override
  String nextRun(String date) {
    return 'próxima $date';
  }

  @override
  String get firstRun => 'Primera vez';

  @override
  String get ruleDeleted => 'Regla eliminada';

  @override
  String get emptyRecurringTitle => 'Aún no hay reglas recurrentes';

  @override
  String get emptyRecurringBody =>
      'Crea una para las facturas y transferencias que se repiten cada semana, mes o año.';

  @override
  String get recurringSubscription => 'Suscripción';

  @override
  String get recurringSubscriptionHint => 'Streaming, apps, membresías';

  @override
  String get recurringSectionSubscriptions => 'Suscripciones';

  @override
  String get recurringSectionBills => 'Facturas';

  @override
  String get recurringSectionIncome => 'Ingresos y ahorro';

  @override
  String get recurringEveryMonth => 'Sale cada mes';

  @override
  String recurringPerMonth(String amount) {
    return '$amount al mes';
  }

  @override
  String recurringPerYear(String amount) {
    return '$amount al año';
  }

  @override
  String recurringSubscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suscripciones',
      one: '1 suscripción',
    );
    return '$_temp0';
  }

  @override
  String get recurringDueToday => 'hoy';

  @override
  String get recurringDueTomorrow => 'mañana';

  @override
  String recurringDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'en $count días',
      one: 'en 1 día',
    );
    return '$_temp0';
  }

  @override
  String get recurringPaused => 'En pausa';

  @override
  String recurringEntryActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activas',
      one: '1 activa',
    );
    return '$_temp0';
  }

  @override
  String get recurringEntryEmpty => 'Añade el alquiler, suscripciones…';

  @override
  String get categoriesTitle => 'Categorías';

  @override
  String get categoryName => 'Nombre de la categoría';

  @override
  String get newCategory => 'Nueva categoría';

  @override
  String get renameCategory => 'Cambiar nombre';

  @override
  String get categoryInUse =>
      'Esta categoría se usa en un movimiento y no se puede eliminar.';

  @override
  String get categoryDeleted => 'Categoría eliminada';

  @override
  String get kindExpense => 'Gasto';

  @override
  String get kindIncome => 'Ingreso';

  @override
  String get cancel => 'Cancelar';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get todayGroup => 'HOY';

  @override
  String get thisWeekGroup => 'ESTA SEMANA';

  @override
  String get laterGroup => 'MÁS ADELANTE';

  @override
  String get earlier => 'Anteriores';

  @override
  String get allDay => 'Todo el día';

  @override
  String get newEvent => 'Nuevo evento';

  @override
  String get editEvent => 'Editar evento';

  @override
  String get eventTitleHint => 'Título del evento';

  @override
  String get location => 'Lugar';

  @override
  String get locationHint => 'Lugar';

  @override
  String get reminder => 'Recordatorio';

  @override
  String get reminderNone => 'Ninguno';

  @override
  String get reminder15m => '15 min';

  @override
  String get reminder1h => '1 hora';

  @override
  String get reminder1d => '1 día';

  @override
  String get reminder1w => '1 semana';

  @override
  String get noReminder => 'Sin recordatorio';

  @override
  String remindBefore(String label) {
    return 'Recordar $label antes';
  }

  @override
  String reminderBody(String label, String time) {
    return 'en $label · $time';
  }

  @override
  String get pinCountdown => 'Fijar cuenta atrás en Inicio';

  @override
  String get showCountdownOnHome => 'Mostrar cuenta atrás en Inicio';

  @override
  String get deleteEvent => 'Eliminar evento';

  @override
  String deleteEventConfirm(String title) {
    return '¿Eliminar \"$title\"? No se puede deshacer.';
  }

  @override
  String get eventDeleted => 'Evento eliminado';

  @override
  String deleteRepeatingEventConfirm(String title) {
    return '¿Eliminar \"$title\" y todas sus repeticiones? Aún no hay excepciones para una sola fecha, así que se elimina toda la serie. No se puede deshacer.';
  }

  @override
  String get eventEnds => 'Termina';

  @override
  String get eventEndDate => 'Fecha de fin';

  @override
  String get eventEndTime => 'Hora de fin';

  @override
  String get eventEndError => 'El final debe ser posterior al inicio.';

  @override
  String get repeat => 'Repetir';

  @override
  String get repeatNever => 'Nunca';

  @override
  String get repeatDaily => 'Diario';

  @override
  String get repeatWeekly => 'Semanal';

  @override
  String get repeatEveryTwoWeeks => 'Cada 2 semanas';

  @override
  String get repeatMonthly => 'Mensual';

  @override
  String get repeatYearly => 'Anual';

  @override
  String get repeatUntil => 'Hasta';

  @override
  String get repeatUntilDate => 'Fecha límite';

  @override
  String get repeatUntilError =>
      'La fecha límite es anterior a la primera repetición.';

  @override
  String get repeatSeriesNote => 'Los cambios se aplican a toda la serie.';

  @override
  String repeatsUntil(String rule, String date) {
    return '$rule hasta el $date';
  }

  @override
  String get eventWhatsHappening => '¿Qué pasa?';

  @override
  String get addEvent => 'Añadir evento';

  @override
  String get eventChipDate => 'Fecha';

  @override
  String get eventChipTime => 'Hora';

  @override
  String get eventChipMore => 'Más';

  @override
  String get eventMoreTitle => 'Más';

  @override
  String get eventPinned => 'Fijado';

  @override
  String get eventAudienceTogether => 'Juntos';

  @override
  String get eventAudienceJustMe => 'Solo yo';

  @override
  String get eventPersonalYou => 'Solo tú';

  @override
  String eventPersonalPartner(String name) {
    return 'Solo $name';
  }

  @override
  String get tomorrow => 'Mañana';

  @override
  String get thisWeekend => 'Este fin de semana';

  @override
  String get nextWeek => 'La próxima semana';

  @override
  String get eventStarts => 'Empieza';

  @override
  String get eventLastDay => 'Último día';

  @override
  String get durationHalfHour => '30 min';

  @override
  String get durationOneHour => '1 hora';

  @override
  String get durationTwoHours => '2 horas';

  @override
  String get durationEvening => 'Toda la tarde';

  @override
  String get durationNoEnd => 'Sin fin';

  @override
  String get repeatEveryDay => 'Cada día';

  @override
  String get repeatEveryWeek => 'Cada semana';

  @override
  String get repeatEveryTwoWeeksPhrase => 'Cada 2 semanas';

  @override
  String get repeatEveryMonth => 'Cada mes';

  @override
  String get repeatEveryYear => 'Cada año';

  @override
  String eventSummaryRepeat(String rule, String when) {
    return '$rule · desde $when';
  }

  @override
  String eventSummaryUntil(String summary, String date) {
    return '$summary · hasta $date';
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
    return 'Cuándo: $summary. Toca para cambiar la fecha.';
  }

  @override
  String reminderChipValue(String label) {
    return '$label antes';
  }

  @override
  String get calendarWeek => 'Semana';

  @override
  String get calendarMonth => 'Mes';

  @override
  String get calendarToday => 'Hoy';

  @override
  String get calendarNothingThisDay => 'Nada planeado este día';

  @override
  String calendarDayLabel(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      many: '$count eventos',
      one: '1 evento',
      zero: 'sin eventos',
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
      other: '$days días',
      many: '$days días',
      one: '$days día',
      zero: 'Hoy',
    );
    return 'FIJADO · $_temp0';
  }

  @override
  String get seeAll => 'Ver todo';

  @override
  String get homeActiveLists => 'Listas activas';

  @override
  String get homeUpcoming => 'Próximamente';

  @override
  String get homeRecentActivity => 'Actividad reciente';

  @override
  String homeSpentTogether(String month) {
    return 'Gastado juntos en $month';
  }

  @override
  String homeSpent(String month) {
    return 'Gastado en $month';
  }

  @override
  String get homeInviteTitle => 'Hecho para dos';

  @override
  String get homeInviteBody =>
      'Invita a alguien y comparte todo lo que has añadido aquí.';

  @override
  String get homeInviteAction => 'Invitar';

  @override
  String get homeInviteDismiss => 'Cerrar';

  @override
  String homeExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gastos',
      one: '1 gasto',
    );
    return '$_temp0';
  }

  @override
  String activityAddedItem(String name, String item, String list) {
    return '$name añadió $item a $list';
  }

  @override
  String activityAddedItems(String name, int count, String list) {
    return '$name añadió $count elementos a $list';
  }

  @override
  String activityCheckedItem(String name, String item, String list) {
    return '$name marcó $item en $list';
  }

  @override
  String activityCheckedItems(String name, int count, String list) {
    return '$name marcó $count elementos en $list';
  }

  @override
  String checkedByCaption(String name) {
    return 'por $name';
  }

  @override
  String activityLoggedExpense(String name, String amount) {
    return '$name registró $amount';
  }

  @override
  String activityLoggedExpenseIn(String name, String amount, String category) {
    return '$name registró $amount · $category';
  }

  @override
  String activityAddedEvent(String name, String title, String date) {
    return '$name añadió $title el $date';
  }

  @override
  String partnerActive(String name, String ago) {
    return 'Actividad de $name $ago';
  }

  @override
  String partnerJoined(String name) {
    return '$name se ha unido';
  }

  @override
  String get partnerJoinedGeneric => 'La otra persona se ha unido';

  @override
  String partnerDeletedAccount(String name) {
    return '$name eliminó su cuenta. Tus listas, tu dinero y tus fechas siguen aquí.';
  }

  @override
  String get partnerDeletedAccountGeneric =>
      'La otra persona eliminó su cuenta. Tus listas, tu dinero y tus fechas siguen aquí.';

  @override
  String get pinHintTitle => 'Fija un evento';

  @override
  String get pinHintBody =>
      'Fija una fecha en Calendario y aparecerá aquí como cuenta atrás.';

  @override
  String get openCalendar => 'Abrir Calendario';

  @override
  String get relativeJustNow => 'ahora mismo';

  @override
  String relativeMinutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String relativeHoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String get relativeYesterday => 'ayer';

  @override
  String relativeDaysAgo(int count) {
    return 'hace $count días';
  }

  @override
  String get splashOffline =>
      'No se puede conectar con el servidor. Reintentando…';

  @override
  String get splashRetry => 'Reintentar';

  @override
  String countdownDaysShort(int days) {
    return '$days d';
  }

  @override
  String get countdownTomorrow => 'Mañana';

  @override
  String get pinnedLabel => 'Fijado';

  @override
  String get syncDone => 'Sincronizado';

  @override
  String get budget => 'Presupuesto';

  @override
  String get budgetOptional => 'Presupuesto (opcional)';

  @override
  String get budgetNone => 'Sin presupuesto';

  @override
  String get budgetSet => 'Definir presupuesto';

  @override
  String get budgetEdit => 'Editar presupuesto';

  @override
  String get budgetRemove => 'Quitar presupuesto';

  @override
  String get budgetSpentSoFar => 'Gastado hasta ahora';

  @override
  String budgetOf(String spent, String budget) {
    return '$spent de $budget';
  }

  @override
  String budgetRemaining(String amount) {
    return '$amount restantes';
  }

  @override
  String budgetOverBy(String amount) {
    return '$amount por encima del presupuesto';
  }

  @override
  String budgetSemantics(
    String budget,
    String spent,
    String planned,
    String status,
  ) {
    return 'Presupuesto $budget. $spent gastados, $planned previstos. $status';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String get doneAction => 'Listo';

  @override
  String get swipeDeleteHint => 'Desliza a la izquierda para eliminar';

  @override
  String get deleteItemConfirmTitle => '¿Eliminar este elemento?';

  @override
  String get deleteItemConfirmBody => 'Se eliminará para los dos.';

  @override
  String get deleteConfirmBodySolo => 'Se eliminará.';

  @override
  String get itemSaved => 'Guardado';

  @override
  String get itemTitleHint => 'Elemento';

  @override
  String get itemNotesHint => 'Añade notas';

  @override
  String get chipPrice => 'Precio';

  @override
  String get chipPriceRemove => 'Quitar precio';

  @override
  String get chipAssignee => 'Responsable';

  @override
  String get chipLink => 'Enlace';

  @override
  String get dueTomorrow => 'Mañana';

  @override
  String get dueThisWeekend => 'Este fin de semana';

  @override
  String get dueNextWeek => 'La próxima semana';

  @override
  String get dueCalendar => 'Elegir fecha';

  @override
  String get dueDateTitle => 'Fecha límite';

  @override
  String get assigneeTitle => 'Asignado a';

  @override
  String get linkTitle => 'Enlace';

  @override
  String get settingsLanguageSection => 'IDIOMA';

  @override
  String get settingsLanguageSystem => 'Idioma del dispositivo';

  @override
  String get onboardingTitle => 'Preparemos tu espacio';

  @override
  String get onboardingShoppingList => 'Crear una lista de la compra';

  @override
  String get onboardingExpense => 'Registrar un gasto compartido';

  @override
  String get onboardingExpenseSolo => 'Registrar un gasto';

  @override
  String get onboardingEvent => 'Añadir una fecha para recordar';

  @override
  String get onboardingSkip => 'Omitir por ahora';

  @override
  String get onboardingShoppingListName => 'Compra';

  @override
  String settingsCurrencyChangeTitle(String code) {
    return '¿Cambiar la moneda a $code?';
  }

  @override
  String settingsCurrencyChangeBody(String name) {
    return 'Ambos verán los importes en $name. Los importes existentes no se convierten.';
  }

  @override
  String settingsCurrencyChangeBodySolo(String name) {
    return 'Los importes se mostrarán en $name. Los importes existentes no se convierten.';
  }

  @override
  String get settingsCurrencyChangeConfirm => 'Cambiar';

  @override
  String get settingsCurrencyOffline =>
      'No tienes conexión. Conéctate a internet para cambiar la moneda.';

  @override
  String get oftenAdded => 'Añadidos a menudo';

  @override
  String get startShopping => 'Ir de compras';

  @override
  String shoppingProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get shoppingInCart => 'En el carrito';

  @override
  String get shoppingAllDone => 'Todo listo';

  @override
  String get shoppingAllDoneBody => 'Todo está en el carrito.';

  @override
  String get shoppingFinish => 'Terminar';

  @override
  String get logAsExpense => 'Registrar como gasto';

  @override
  String listExpenseNote(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      many: '$count elementos',
      one: '1 elemento',
    );
    return '$name · $_temp0';
  }

  @override
  String get expenseLogged => 'Gasto registrado';

  @override
  String get clearTickedItems => 'Quitar elementos marcados';

  @override
  String itemsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos quitados',
      many: '$count elementos quitados',
      one: '1 elemento quitado',
    );
    return '$_temp0';
  }

  @override
  String get shoppingEmpty => 'No queda nada por comprar';

  @override
  String get overviewEntryTitle => 'Resumen de gastos';

  @override
  String get overviewEntrySubtitle => 'Por categoría y por quién pagó';

  @override
  String get overviewTitle => 'Gastos';

  @override
  String get overviewTotalCaption => 'TOTAL GASTADO';

  @override
  String get overviewFirstMonth => 'Primer mes';

  @override
  String overviewLess(String amount, String month) {
    return '$amount menos que en $month';
  }

  @override
  String overviewMore(String amount, String month) {
    return '$amount más que en $month';
  }

  @override
  String overviewSame(String month) {
    return 'Igual que en $month';
  }

  @override
  String get overviewByCategory => 'Por categoría';

  @override
  String get overviewUncategorized => 'Sin categoría';

  @override
  String get overviewWhoPaid => 'Quién pagó';

  @override
  String overviewYouPaid(String amount) {
    return 'Pagaste $amount';
  }

  @override
  String overviewPartnerPaid(String name, String amount) {
    return '$name pagó $amount';
  }

  @override
  String overviewSharedPaid(String amount) {
    return 'Compartido $amount';
  }

  @override
  String get overviewDaily => 'Ritmo diario';

  @override
  String overviewEmptyTitle(String month) {
    return 'Sin gastos en $month';
  }

  @override
  String get overviewEmptyBody => 'Añade un gasto y aparecerá aquí.';

  @override
  String get overviewPrevMonth => 'Mes anterior';

  @override
  String get overviewNextMonth => 'Mes siguiente';

  @override
  String overviewCategorySemantics(String name, int percent) {
    return '$name $percent por ciento';
  }

  @override
  String overviewChartSemantics(String summary) {
    return 'Gastos por categoría: $summary';
  }

  @override
  String overviewDailySemantics(int day) {
    return 'Gastos diarios, el máximo el día $day';
  }

  @override
  String get shortcutAddToList => 'Añadir a la lista';

  @override
  String get shortcutLogExpense => 'Registrar gasto';

  @override
  String get shortcutAddEvent => 'Añadir evento';

  @override
  String get shortcutStartShopping => 'Ir de compras';

  @override
  String deepLinkItemAdded(String item, String list) {
    return '$item añadido a $list';
  }

  @override
  String get widgetWhenToday => 'Hoy';

  @override
  String get widgetWhenTomorrow => 'Mañana';

  @override
  String widgetWhenInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count días',
      many: 'En $count días',
      one: 'En $count día',
    );
    return '$_temp0';
  }

  @override
  String get widgetNoUpcoming => 'No hay fechas próximas';

  @override
  String get widgetNoUpcomingHint => 'Planifiquen algo juntos.';

  @override
  String get widgetNoUpcomingHintSolo => 'Añade una fecha para verla aquí.';

  @override
  String get widgetNotPaired => 'Aún sin vincular';

  @override
  String get widgetNoLists => 'Aún no hay listas';

  @override
  String get widgetListDone => 'No queda nada por comprar';

  @override
  String widgetMore(int count) {
    return '+$count más';
  }

  @override
  String pushPrimerTitle(String name) {
    return '¿Quieres un aviso cuando $name añada algo?';
  }

  @override
  String get pushPrimerTitleNoName =>
      '¿Quieres un aviso cuando la otra persona añada algo?';

  @override
  String get pushPrimerBody =>
      'Te avisaremos de listas, gastos y planes compartidos. Tú eliges qué, y puedes definir horas de silencio.';

  @override
  String get pushPrimerAccept => 'Activar';

  @override
  String get pushPrimerDecline => 'Ahora no';

  @override
  String get pushToastOpen => 'Abrir';

  @override
  String get settingsNotificationsSection => 'NOTIFICACIONES';

  @override
  String get notifEnabled => 'Notificaciones';

  @override
  String get notifLists => 'Cambios en listas';

  @override
  String get notifExpenses => 'Gastos';

  @override
  String get notifCalendar => 'Calendario';

  @override
  String get notifQuietHours => 'Horas de silencio';

  @override
  String get notifQuietFrom => 'Desde';

  @override
  String get notifQuietTo => 'Hasta';

  @override
  String get notifQuietHint => 'Sin notificaciones entre estas horas.';

  @override
  String get notifSystemOff =>
      'Las notificaciones de Oboje están desactivadas en los ajustes del móvil. Puedes permitirlas allí cuando quieras.';

  @override
  String get plusHeroSubtitle => 'para los dos';

  @override
  String get plusHeroSubtitleSolo => 'para ti, y para quien se una contigo';

  @override
  String get plusBadge => 'Plus';

  @override
  String get plusBenefitsTitle => 'Lo que incluye';

  @override
  String get plusBenefitPhotos => 'Fotos en elementos y recibos';

  @override
  String get plusBenefitBudgets => 'Presupuestos de listas y categorías';

  @override
  String get plusBenefitOverview =>
      'Resumen de gastos, tendencias y exportación CSV';

  @override
  String get plusBenefitGoals => 'Más de una meta de ahorro';

  @override
  String get plusBenefitWidgets => 'Widgets en la pantalla de inicio';

  @override
  String get plusBenefitPhoneCalendars =>
      'Sincronización en ambos sentidos con el calendario del móvil';

  @override
  String get plusBenefitAppIcons => 'Iconos de app alternativos';

  @override
  String get plusPlanYearly => 'Anual';

  @override
  String get plusPlanMonthly => 'Mensual';

  @override
  String get plusSavePercent => 'Ahorra un 37 %';

  @override
  String plusPricePerYear(String price) {
    return '$price/año';
  }

  @override
  String plusPricePerMonth(String price) {
    return '$price/mes';
  }

  @override
  String get plusPlaceholderYearlyPrice => '29,99 €';

  @override
  String get plusPlaceholderMonthlyPrice => '3,99 €';

  @override
  String get plusStartTrial => 'Empezar prueba gratuita de 7 días';

  @override
  String get plusComingSoon => 'Próximamente';

  @override
  String get plusRestore => 'Restaurar compras';

  @override
  String get plusSmallPrint =>
      'La suscripción se renueva automáticamente hasta que la canceles. Puedes cancelarla en cualquier momento en los ajustes de App Store o Google Play.';

  @override
  String get plusTerms => 'Términos';

  @override
  String get plusPrivacy => 'Privacidad';

  @override
  String get plusReassurance => 'Una suscripción cubre a los dos';

  @override
  String get plusReassuranceSolo =>
      'Cuando alguien se una, Plus os cubrirá a los dos';

  @override
  String get plusNoticeUnavailable => 'Las compras aún no están disponibles.';

  @override
  String get plusNoticeRestored => 'Compras restauradas.';

  @override
  String get plusNoticeNothingToRestore => 'Nada que restaurar.';

  @override
  String get plusNoticeFailed => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get plusSubscribe => 'Suscribirse';

  @override
  String get plusNoticeNetwork =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String get plusNoticeNotAllowed =>
      'Las compras no están permitidas en este dispositivo o cuenta.';

  @override
  String get plusNoticePending => 'Tu compra está pendiente de aprobación.';

  @override
  String plusSettingsActiveUntil(String date) {
    return 'Activo hasta el $date';
  }

  @override
  String get plusSettingsFree => 'Gratis';

  @override
  String get plusGoalLockedHint =>
      'Una segunda meta de ahorro es parte de Oboje Plus';

  @override
  String get widgetLocked => 'Desbloquear con Oboje Plus';

  @override
  String get monthlyBudgetTitle => 'Presupuesto de este mes';

  @override
  String get monthlyBudgetEmptyPrompt => 'Fija un límite mensual';

  @override
  String get monthlyBudgetSheetTitle => 'Límite mensual';

  @override
  String get monthlyBudgetRemove => 'Quitar límite';

  @override
  String monthlyBudgetOfLimit(String limit) {
    return 'de $limit';
  }

  @override
  String monthlyBudgetLeft(String amount) {
    return '$amount restantes';
  }

  @override
  String monthlyBudgetOver(String amount) {
    return '$amount por encima';
  }

  @override
  String monthlyBudgetDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count días',
      one: 'Queda 1 día',
    );
    return '$_temp0';
  }

  @override
  String monthlyBudgetPerDay(String amount) {
    return '≈ $amount al día';
  }

  @override
  String monthlyBudgetLeftThisMonth(String amount) {
    return '$amount restantes este mes';
  }

  @override
  String monthlyBudgetLeftAfterThis(String amount) {
    return '$amount restantes después de esto';
  }

  @override
  String monthlyBudgetOverTheLimit(String amount) {
    return '$amount por encima del límite';
  }

  @override
  String get monthlyBudgetOffline =>
      'No tienes conexión. Conéctate a internet para actualizar el límite mensual.';

  @override
  String monthlyBudgetSemantics(String spent, String limit, String status) {
    return 'Presupuesto de este mes: $spent gastados de $limit, $status';
  }

  @override
  String get settingsAboutSection => 'ACERCA DE';

  @override
  String get whatsNewTitle => 'Novedades';

  @override
  String whatsNewSheetTitle(String version) {
    return 'Novedades en $version';
  }

  @override
  String get whatsNewGotIt => 'Entendido';

  @override
  String whatsNewVersionLabel(String version) {
    return 'Versión $version';
  }

  @override
  String get whatsNew110CalendarSyncTitle =>
      'Sincroniza con el calendario del móvil';

  @override
  String get whatsNew110CalendarSyncBody =>
      'Los eventos compartidos van al calendario que elijas, y los cambios que hagas allí vuelven a Oboje.';

  @override
  String get whatsNew110MoneyToolsTitle => 'Dinero más claro';

  @override
  String get whatsNew110MoneyToolsBody =>
      'Presupuestos por categoría con aviso al 80 % y al 100 %, tendencias de varios meses y exportación CSV.';

  @override
  String get whatsNew110ReceiptArchiveTitle => 'Archivo de recibos';

  @override
  String get whatsNew110ReceiptArchiveBody =>
      'Todos los recibos en un solo lugar, con la fecha de garantía y un recordatorio un mes antes de que venza.';

  @override
  String get whatsNew110BudgetTitle => 'Límite de gasto mensual';

  @override
  String get whatsNew110BudgetBody =>
      'Fija un límite mensual en Dinero y ve cuánto queda mientras añades gastos.';

  @override
  String get whatsNew110ReceiptTitle => 'Escanear recibos';

  @override
  String get whatsNew110ReceiptBody =>
      'Haz una foto al recibo para rellenar el total y la fecha; la foto se queda con el gasto.';

  @override
  String get whatsNew110ScanListTitle => 'Escanear una lista de la compra';

  @override
  String get whatsNew110ScanListBody =>
      'Haz una foto a una lista escrita a mano y sus elementos se añadirán a la tuya.';

  @override
  String get whatsNew110CalendarWidgetsTitle => 'Widgets de calendario';

  @override
  String get whatsNew110CalendarWidgetsBody =>
      'Tu próxima fecha en un widget pequeño, o la semana que viene en uno más grande.';

  @override
  String get whatsNew110WeeklyCheckInTitle => 'Resumen semanal';

  @override
  String get whatsNew110WeeklyCheckInBody =>
      'Un vistazo breve a vuestra semana compartida, cada domingo.';

  @override
  String get whatsNew110MomentsTitle =>
      'Pequeños agradecimientos y resumen mensual';

  @override
  String get whatsNew110MomentsBody =>
      'Envía un agradecimiento rápido y mira en el resumen mensual lo que habéis logrado juntos.';

  @override
  String get whatsNew110CalendarFixesTitle => 'Correcciones en el calendario';

  @override
  String get whatsNew110CalendarFixesBody =>
      'Los eventos conservan la fecha que elegiste y las cuentas atrás son exactas.';

  @override
  String get widgetNothingPlanned => 'Nada planeado';

  @override
  String get widgetAddDateHint => 'Añadir una fecha';

  @override
  String get thanksAction => 'Gracias';

  @override
  String get thanksDone => 'Gracias enviadas';

  @override
  String activityThankedYou(String name, String what) {
    return '$name te dio las gracias por $what';
  }

  @override
  String activityThankedYouPlain(String name) {
    return '$name te dio las gracias';
  }

  @override
  String get notifThanks => 'Agradecimientos';

  @override
  String recapTitleTogether(String month) {
    return 'Vuestro $month juntos';
  }

  @override
  String recapTitleSolo(String month) {
    return 'Tu $month';
  }

  @override
  String get recapCardSubtitle => 'Mirad cómo fue';

  @override
  String get recapCardSubtitleSolo => 'Mira cómo fue';

  @override
  String get recapDismiss => 'Ocultar resumen';

  @override
  String get recapIntroBody => 'Esto es lo que habéis logrado entre los dos.';

  @override
  String get recapIntroBodySolo => 'Un repaso solo para ti.';

  @override
  String recapDatesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'citas en vuestro calendario',
      one: 'cita en vuestro calendario',
    );
    return '$_temp0';
  }

  @override
  String recapTickedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'elementos marcados',
      one: 'elemento marcado',
    );
    return '$_temp0';
  }

  @override
  String recapListsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'listas completadas',
      one: 'lista completada',
    );
    return '$_temp0';
  }

  @override
  String get recapSpentTogether => 'gastado juntos';

  @override
  String get recapSpent => 'gastado';

  @override
  String get recapWhereItWent => 'En qué se fue';

  @override
  String recapChangeLess(int percent) {
    return '$percent % menos que el mes anterior';
  }

  @override
  String recapChangeMore(int percent) {
    return '$percent % más que el mes anterior';
  }

  @override
  String get recapChangeSame => 'Más o menos como el mes anterior';

  @override
  String recapGoalAt(String name, int percent) {
    return '$name va por el $percent %';
  }

  @override
  String recapGoalSaved(String amount) {
    return '$amount ahorrados en el mes';
  }

  @override
  String recapGoalReached(String name) {
    return 'Meta alcanzada: $name';
  }

  @override
  String recapThanksLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'agradecimientos compartidos',
      one: 'agradecimiento compartido',
    );
    return '$_temp0';
  }

  @override
  String recapHighlightBusiestWeek(String range) {
    return 'La semana más movida fue $range';
  }

  @override
  String recapHighlightTopList(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return 'Lo más marcado: $name ($_temp0)';
  }

  @override
  String get recapYou => 'Tú';

  @override
  String get recapDone => 'Listo';

  @override
  String get goalCelebrationTitle => '¡Meta alcanzada!';

  @override
  String goalCelebrationBody(String name) {
    return 'Habéis alcanzado $name juntos.';
  }

  @override
  String goalCelebrationBodySolo(String name) {
    return 'Has alcanzado $name.';
  }

  @override
  String get goalCelebrationButton => '¡Genial!';

  @override
  String get checkinCardTitle => 'Vuestra semana compartida';

  @override
  String get checkinCardTitleSolo => 'Tu semana';

  @override
  String get checkinCardBody =>
      'Repasa la semana que acaba y mira la que viene. Solo te lleva dos minutos.';

  @override
  String get checkinCardAction => 'Empezar';

  @override
  String get checkinSkip => 'Omitir';

  @override
  String get checkinLoadError =>
      'No se pudo preparar tu semana. Inténtalo de nuevo en un momento.';

  @override
  String get checkinSectionGoals => 'Metas de ahorro';

  @override
  String get checkinWeekHeadline => 'Así fue vuestra semana compartida';

  @override
  String get checkinWeekHeadlineSolo => 'Así fue tu semana';

  @override
  String checkinEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
    );
    return '$_temp0 en el calendario';
  }

  @override
  String checkinMore(int count) {
    return '+$count más';
  }

  @override
  String checkinTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos marcados',
      one: '1 elemento marcado',
    );
    return '$_temp0';
  }

  @override
  String checkinTickedSplit(int me, int partner, String name) {
    return 'Tú: $me · $name: $partner';
  }

  @override
  String checkinAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos nuevos añadidos',
      one: '1 elemento nuevo añadido',
    );
    return '$_temp0';
  }

  @override
  String checkinMoneyHeadline(String amount) {
    return '$amount gastados esta semana';
  }

  @override
  String checkinMoneyExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gastos',
      one: '1 gasto',
    );
    return 'en $_temp0';
  }

  @override
  String checkinMoneyTop(String category, String amount) {
    return 'Categoría principal: $category ($amount)';
  }

  @override
  String checkinBudgetLeft(String amount, String month, String perDay) {
    return 'Quedan $amount para el resto de $month, ≈ $perDay al día';
  }

  @override
  String checkinBudgetLeftOnly(String amount, String month) {
    return 'Quedan $amount para el resto de $month';
  }

  @override
  String checkinBudgetOver(String amount, String month) {
    return '$amount por encima del límite de $month';
  }

  @override
  String checkinBudgetUsedUp(String month) {
    return 'El límite de $month está agotado';
  }

  @override
  String get checkinGoalsHeadline => 'Cómo van tus metas';

  @override
  String checkinGoalDelta(String amount) {
    return '$amount esta semana';
  }

  @override
  String checkinGoalProgress(int percent) {
    return '$percent % conseguido';
  }

  @override
  String get checkinGoalReached => 'Meta alcanzada';

  @override
  String get checkinGoalCrossed => 'Alcanzada esta semana';

  @override
  String get checkinAheadHeadline => 'Un vistazo a la semana que viene';

  @override
  String get checkinAheadEvents => 'Eventos';

  @override
  String get checkinAheadPayments => 'Pagos pendientes';

  @override
  String get checkinAheadItems => 'Elementos con fecha';

  @override
  String get checkinQuietTitle => 'Una semana tranquila';

  @override
  String get checkinQuietBody =>
      'No hay mucho que contar, y está perfecto. Disfruta de la calma.';

  @override
  String get checkinDoneTitle => 'Todo al día';

  @override
  String get checkinDoneBody => 'Hasta el próximo domingo.';

  @override
  String get checkinNotificationTitle => 'Vuestra semana compartida está lista';

  @override
  String get checkinNotificationTitleSolo => 'Tu semana está lista';

  @override
  String get checkinNotificationBody =>
      'Tómate dos minutos para mirar atrás y adelante.';

  @override
  String get notifWeeklyCheckin => 'Resumen semanal los domingos';

  @override
  String get plusBenefitScan => 'Escanear recibos y listas';

  @override
  String get plusBenefitReceipts =>
      'Archivo de recibos y recordatorios de garantía';

  @override
  String get scanReceiptAction => 'Escanear recibo';

  @override
  String get scanListAction => 'Escanear una lista';

  @override
  String get scanReading => 'Leyendo…';

  @override
  String get scanReceiptFilledBoth =>
      'Importe y fecha rellenados desde el recibo. Compruébalos antes de guardar.';

  @override
  String get scanReceiptFilledAmount =>
      'Importe rellenado desde el recibo. Compruébalo antes de guardar.';

  @override
  String get scanReceiptNoTotal =>
      'No hemos encontrado el total en el recibo. Escríbelo tú; la foto se guarda con el gasto.';

  @override
  String get scanListNoItems =>
      'No hemos encontrado elementos en la foto. Prueba con una foto más nítida.';

  @override
  String get scanListReviewTitle => 'Elementos encontrados';

  @override
  String get scanListReviewHint => 'Edita o desmarca lo que no necesites.';

  @override
  String scanListAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count elementos',
      one: 'Añadir 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get scanFeedbackQuestion => '¿Ha acertado el escaneo?';

  @override
  String get scanFeedbackThanks => '¡Gracias por contárnoslo!';

  @override
  String get scanFeedbackGood => 'Sí, ha acertado';

  @override
  String get scanFeedbackBad => 'No, se ha equivocado';

  @override
  String get scanFeedbackAddComment => 'Añadir un comentario';

  @override
  String get scanFeedbackEditComment => 'Editar comentario';

  @override
  String get scanFeedbackCommentTitle => 'Cuéntanos más';

  @override
  String get scanFeedbackCommentHint =>
      '¿Qué salió bien o mal? La tienda, la letra, el idioma…';

  @override
  String get scanFeedbackSend => 'Enviar';

  @override
  String get receiptAttachFailed =>
      'Guardado, pero no se pudo adjuntar la foto del recibo.';

  @override
  String get receiptPhotoLoadFailed =>
      'No se pudo cargar esta foto. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get receiptsTitle => 'Recibos';

  @override
  String get receiptsSearchHint => 'Buscar recibos';

  @override
  String get receiptsAllMonths => 'Todos los meses';

  @override
  String get receiptsMonthPickerTitle => 'Filtrar por mes';

  @override
  String get receiptsEmptyTitle => 'Aún no hay recibos';

  @override
  String get receiptsEmptyBody =>
      'Las fotos que adjuntes a tus gastos o captures al escanear un recibo aparecerán aquí.';

  @override
  String get receiptsFilteredEmptyTitle => 'Ningún recibo coincide';

  @override
  String get receiptsFilteredEmptyBody =>
      'Prueba a borrar la búsqueda o los filtros.';

  @override
  String get receiptsClearFilters => 'Borrar filtros';

  @override
  String get receiptsOpenExpense => 'Abrir gasto';

  @override
  String get warrantiesTitle => 'Garantías';

  @override
  String allWarrantiesRow(int count) {
    return 'Todas las garantías ($count)';
  }

  @override
  String get allWarrantiesTitle => 'Todas las garantías';

  @override
  String get warrantiesActiveSection => 'Activas';

  @override
  String get warrantiesExpiredSection => 'Caducadas';

  @override
  String get warrantyEndsToday => 'Caduca hoy';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count días',
      one: 'Queda 1 día',
    );
    return '$_temp0';
  }

  @override
  String warrantyMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count meses',
      one: 'Queda 1 mes',
    );
    return '$_temp0';
  }

  @override
  String warrantyYearsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count años',
      one: 'Queda 1 año',
    );
    return '$_temp0';
  }

  @override
  String get warrantyExpired => 'Caducada';

  @override
  String get warrantyChip => 'Garantía';

  @override
  String warrantyUntil(String date) {
    return 'Garantía hasta $date';
  }

  @override
  String get warrantyPickerTitle => 'Garantía';

  @override
  String get warrantyPreset1Year => '1 año';

  @override
  String get warrantyPreset2Years => '2 años';

  @override
  String get warrantyPreset3Years => '3 años';

  @override
  String get warrantyPickDate => 'Elegir fecha';

  @override
  String get warrantyRemove => 'Quitar garantía';

  @override
  String get warrantyNotificationTitle => 'La garantía caduca pronto';

  @override
  String warrantyNotificationBody(String title, String date) {
    return 'La garantía de $title termina el $date';
  }

  @override
  String get categoryActionRename => 'Renombrar';

  @override
  String get categoryActionSetBudget => 'Fijar presupuesto mensual';

  @override
  String get categoryActionEditBudget => 'Editar presupuesto mensual';

  @override
  String get categoryActionDelete => 'Eliminar';

  @override
  String categoryBudgetSheetTitle(String category) {
    return 'Presupuesto para $category';
  }

  @override
  String get categoryBudgetRemove => 'Quitar presupuesto';

  @override
  String get categoryBudgetsTitle => 'Presupuestos por categoría';

  @override
  String get categoryBudgetsSeeAll => 'Ver todo';

  @override
  String categoryBudgetPreviewLeft(String category, String amount) {
    return '$category: quedan $amount este mes';
  }

  @override
  String categoryBudgetPreviewLeftAfter(String category, String amount) {
    return '$category: quedarán $amount después de esto';
  }

  @override
  String categoryBudgetPreviewOver(String category, String amount) {
    return '$category: $amount por encima';
  }

  @override
  String get categoryBudgetAlertTitle => 'Aviso de presupuesto';

  @override
  String categoryBudgetAlert80(String category) {
    return '$category: 80 % del presupuesto mensual usado';
  }

  @override
  String categoryBudgetAlert100(String category) {
    return '$category: 100 % del presupuesto mensual alcanzado';
  }

  @override
  String get notifBudgetAlerts => 'Avisos de presupuesto';

  @override
  String get trendsTitle => 'Tendencias';

  @override
  String get trendsRange6 => '6 meses';

  @override
  String get trendsRange12 => '12 meses';

  @override
  String get trendsAllCategories => 'Todas';

  @override
  String trendsMoreThanAverage(String amount, int months) {
    return '$amount más que vuestra media de $months meses';
  }

  @override
  String trendsLessThanAverage(String amount, int months) {
    return '$amount menos que vuestra media de $months meses';
  }

  @override
  String trendsSameAsAverage(int months) {
    return 'Justo en vuestra media de $months meses';
  }

  @override
  String trendsAverageLabel(String amount) {
    return 'Med. $amount';
  }

  @override
  String trendsEmptyCaption(int months) {
    return 'Sin gastos en los últimos $months meses';
  }

  @override
  String trendsBarSemantics(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get exportTransactionsAction => 'Exportar transacciones';

  @override
  String get exportRangeThisMonth => 'Este mes';

  @override
  String get exportRangeLast3Months => 'Últimos 3 meses';

  @override
  String get exportRangeThisYear => 'Este año';

  @override
  String get exportRangeEverything => 'Todo';

  @override
  String get exportFailed =>
      'No se pudo crear el archivo de exportación. Inténtalo de nuevo.';

  @override
  String get csvColDate => 'Fecha';

  @override
  String get csvColType => 'Tipo';

  @override
  String get csvColCategory => 'Categoría';

  @override
  String get csvColNote => 'Título / Nota';

  @override
  String get csvColAmount => 'Importe';

  @override
  String get csvColCurrency => 'Moneda';

  @override
  String get csvColPaidBy => 'Pagado por';

  @override
  String get csvColFund => 'Fondo';

  @override
  String get csvColReceipt => 'Recibo';

  @override
  String get csvColWarrantyUntil => 'Garantía hasta';

  @override
  String get csvTypeExpense => 'Gasto';

  @override
  String get csvTypeIncome => 'Ingreso';

  @override
  String get csvTypeFundDeposit => 'Aportación al fondo';

  @override
  String get csvTypeFundWithdrawal => 'Retirada del fondo';

  @override
  String get csvYes => 'Sí';

  @override
  String get csvNo => 'No';

  @override
  String get trendsTooNewCaption =>
      'Tu tendencia se irá completando con los meses';

  @override
  String get phoneExportNewCalendarNotGoogle =>
      'No aparece en Google Calendar. Para verlos allí, elige un calendario de Google abajo.';

  @override
  String phoneExportNotInGoogle(String name) {
    return 'Los eventos de Oboje van a «$name», que Google Calendar no muestra. Usa un calendario de Google para verlos también allí.';
  }

  @override
  String get phoneExportMoveToGoogle => 'Usar un calendario de Google';

  @override
  String get calendarSyncTooltip => 'Sincronizar con tu calendario';

  @override
  String get calendarSyncSheetTitle => 'Sincronización del calendario';

  @override
  String get calendarSyncSheetHint =>
      'Muestra los calendarios de tu móvil en Oboje y añade los eventos de Oboje a Google, iCloud u otro calendario de este móvil. Los cambios hechos allí vuelven a Oboje.';
}
