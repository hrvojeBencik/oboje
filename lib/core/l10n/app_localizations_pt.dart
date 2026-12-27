// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Oboje';

  @override
  String get tabHome => 'Início';

  @override
  String get tabLists => 'Listas';

  @override
  String get tabFinance => 'Dinheiro';

  @override
  String get tabCalendar => 'Agenda';

  @override
  String get emptyHomeTitle => 'Tudo pronto';

  @override
  String get emptyHomeBody =>
      'Adicione uma lista, uma despesa ou uma data com o botão +.';

  @override
  String get quickAddTitle => 'Adicionar';

  @override
  String get quickAddExpense => 'Despesa';

  @override
  String get quickAddExpenseHint => 'Valor, categoria, quem pagou';

  @override
  String get quickAddListItem => 'Item de lista';

  @override
  String get quickAddListItemHint => 'Em qualquer uma das suas listas';

  @override
  String get quickAddEvent => 'Evento';

  @override
  String get quickAddEventHint => 'Data, hora, fixar (opcional)';

  @override
  String get emptyListsTitle => 'Nenhuma lista ainda';

  @override
  String get emptyListsBody =>
      'Crie uma e ela aparece também no celular da outra pessoa.';

  @override
  String get emptyListsBodySolo => 'Crie uma e comece a riscar itens.';

  @override
  String get emptyListsAction => 'Nova lista';

  @override
  String get listsTitle => 'Listas';

  @override
  String get newList => 'Nova lista';

  @override
  String get listName => 'Nome da lista';

  @override
  String get listTypeLabel => 'Tipo';

  @override
  String get listTypeSimple => 'Simples';

  @override
  String get listTypeSimpleHint => 'Checklist rápido';

  @override
  String get listTypeComplex => 'Completa';

  @override
  String get listTypeComplexHint => 'Notas, fotos, custo, prazos';

  @override
  String get templateStartFrom => 'Começar com um modelo';

  @override
  String templateItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get templateGroceries => 'Compras da semana';

  @override
  String get templateGroceriesItems =>
      'Leite|Pão|Ovos|Frutas|Verduras|Café|Macarrão|Queijo|Papel higiênico';

  @override
  String get templateTrip => 'Mala de viagem';

  @override
  String get templateTripItems =>
      'Passaportes|Carregadores|Escovas de dente|Remédios|Óculos de sol|Roupas de banho|Adaptador de tomada|Lanches para a estrada|Algo para ler';

  @override
  String get templateHosting => 'Jantar com convidados';

  @override
  String get templateHostingItems =>
      'Planejar o cardápio|Bebidas|Petiscos|Gelo|Arrumar a sala|Cadeiras extras|Playlist|Velas';

  @override
  String get templateGifts => 'Ideias de presente';

  @override
  String get templateGiftsItems =>
      'Um livro que a pessoa vai amar|Ingressos para show ou teatro|Algo aconchegante para vestir|Um passeio juntos|Algo para a casa|Um cartão escrito à mão';

  @override
  String get templateMoving => 'Mudança';

  @override
  String get templateMovingItems =>
      'Contratar a mudança|Caixas e fita|Etiquetar cada caixa|Mudar o endereço|Transferir a internet|Anotar os medidores|Limpar o lugar antigo|Devolver as chaves';

  @override
  String get templateCleaning => 'Faxina geral';

  @override
  String get templateCleaningItems =>
      'Janelas|Geladeira|Forno|Guarda-roupas|Debaixo das camas|Varanda|Cortinas|Azulejos do banheiro';

  @override
  String get create => 'Criar';

  @override
  String itemsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restantes',
      one: '$count restante',
      zero: 'Tudo certo',
    );
    return '$_temp0';
  }

  @override
  String itemsDone(int done, int total) {
    return '$done de $total concluídos';
  }

  @override
  String estimatedSuffix(String amount) {
    return '$amount est.';
  }

  @override
  String get listDeleted => 'Lista excluída';

  @override
  String get undo => 'Desfazer';

  @override
  String get addItem => 'Adicionar item';

  @override
  String get doneSection => 'Concluídos';

  @override
  String sharedWith(String name) {
    return 'Compartilhada com $name';
  }

  @override
  String get sharedWithPartner => 'Compartilhada com a outra pessoa';

  @override
  String get renameList => 'Renomear lista';

  @override
  String get deleteList => 'Excluir lista';

  @override
  String deleteListConfirm(String name) {
    return 'Excluir \"$name\"? Isso não pode ser desfeito.';
  }

  @override
  String get itemDeleted => 'Item excluído';

  @override
  String get photos => 'Fotos';

  @override
  String get addPhoto => 'Adicionar foto';

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get chooseFromLibrary => 'Escolher da galeria';

  @override
  String get removePhoto => 'Remover foto';

  @override
  String dueLabel(String date) {
    return 'até $date';
  }

  @override
  String get emptyFinanceTitle => 'Nenhuma despesa neste mês';

  @override
  String get emptyFinanceBody =>
      'Toque em + para adicionar uma em três segundos.';

  @override
  String get emptyFinanceAction => 'Adicionar despesa';

  @override
  String get emptyCalendarTitle => 'Nada planejado';

  @override
  String get emptyCalendarBody =>
      'Adicione uma data que vocês dois precisam lembrar.';

  @override
  String get emptyCalendarBodySolo =>
      'Adicione uma data que você quer lembrar.';

  @override
  String get emptyCalendarAction => 'Novo evento';

  @override
  String get syncWaiting => 'Aguardando sincronização';

  @override
  String get syncError =>
      'Algumas alterações não foram salvas. Vamos continuar tentando.';

  @override
  String get offlineBar => 'Offline · as alterações serão sincronizadas depois';

  @override
  String get welcomeTagline =>
      'Produtividade a dois. Listas, dinheiro e planos em um só lugar.';

  @override
  String get continueWithApple => 'Continuar com Apple';

  @override
  String get continueWithGoogle => 'Continuar com Google';

  @override
  String get continueWithEmail => 'Continuar com e-mail';

  @override
  String get termsCaptionLead => 'Ao continuar, você concorda com os ';

  @override
  String get termsCaptionTerms => 'Termos';

  @override
  String get termsCaptionJoin => ' e a ';

  @override
  String get termsCaptionPrivacy => 'Política de Privacidade';

  @override
  String get termsCaptionEnd => '.';

  @override
  String get legalLinkFailed =>
      'Não foi possível abrir a página. Tente novamente.';

  @override
  String get emailAuthTitle => 'E-mail';

  @override
  String get emailAuthSubtitle => 'Entre ou crie uma conta para vocês dois.';

  @override
  String get showPassword => 'Mostrar senha';

  @override
  String get hidePassword => 'Ocultar senha';

  @override
  String get signIn => 'Entrar';

  @override
  String get signUp => 'Cadastrar';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get emailHint => 'E-mail';

  @override
  String get passwordHint => 'Senha';

  @override
  String get forgotPassword => 'Esqueceu a senha?';

  @override
  String get resetEmailSent => 'Confira sua caixa de entrada.';

  @override
  String get invalidEmail => 'Digite um e-mail válido';

  @override
  String get passwordTooShort => 'A senha precisa ter pelo menos 8 caracteres';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get profileSetupTitle => 'Configure seu perfil';

  @override
  String get profileSetupNameHint => 'Seu nome';

  @override
  String get profilePhotoChange => 'Alterar foto';

  @override
  String get profilePhotoRemove => 'Remover foto';

  @override
  String get profileNameRequired => 'Digite seu nome';

  @override
  String get genericError => 'Algo deu errado. Tente novamente.';

  @override
  String get pairingTitle => 'Convidar parceiro(a)';

  @override
  String get pairingInviteSubtitle =>
      'Compartilhe este código com a outra pessoa. Quando ela digitar, vocês dois verão tudo o que há aqui. Vale por 24 horas.';

  @override
  String pairingExpiresCaption(String date) {
    return 'Expira $date';
  }

  @override
  String get pairingNewCode => 'Expirado. Gerar um novo código';

  @override
  String get pairingShareInvite => 'Compartilhar convite';

  @override
  String get pairingCopyCode => 'Copiar código';

  @override
  String pairingInviteMessage(String appName, String code) {
    return 'Entre comigo no $appName! Baixe o aplicativo aqui: https://oboje.app/get\nDepois escolha \"Tenho um código\" e digite $code.';
  }

  @override
  String get pairingCodeCopied => 'Código copiado';

  @override
  String get pairingHaveCode => 'Tenho um código';

  @override
  String get pairingShowMyCode => 'Mostrar meu código';

  @override
  String get pairingContinueSolo => 'Continuar sem parceiro';

  @override
  String get pairingCurrencyPickerTitle => 'Escolher moeda';

  @override
  String get currencyPickerSearchHint => 'Buscar por código, nome ou símbolo';

  @override
  String get currencyPickerCommon => 'Mais usadas';

  @override
  String get currencyPickerAll => 'Todas as moedas';

  @override
  String get currencyPickerNoResults => 'Nenhuma moeda encontrada';

  @override
  String get pairingEnterSubtitle =>
      'Digite o código de 6 caracteres que a outra pessoa compartilhou.';

  @override
  String get pairingConnect => 'Conectar';

  @override
  String get pairingInvalidCode => 'Esse código não é válido';

  @override
  String get pairingExpired => 'Esse código expirou';

  @override
  String get pairingOwnCode => 'Esse é o seu próprio código';

  @override
  String get pairingAlreadyPaired => 'Você já tem uma conexão';

  @override
  String get pairingCurrencyMismatch =>
      'Seu espaço e o da outra pessoa usam moedas diferentes, então seu dinheiro não pode ser levado. Você pode começar do zero.';

  @override
  String get pairingSyncIncomplete =>
      'Não foi possível enviar suas alterações. Verifique sua conexão e tente novamente.';

  @override
  String get pairingUnknownError => 'Algo deu errado. Tente novamente.';

  @override
  String get guestStart => 'Começar sem conta';

  @override
  String get guestOrSignIn => 'ou entre';

  @override
  String get guestAccountTitle => 'Crie sua conta';

  @override
  String get guestAccountBodyInvite =>
      'Você precisa de uma conta para convidar alguém. Suas listas, dinheiro e datas vão com você.';

  @override
  String get guestAccountBodyPlus =>
      'Você precisa de uma conta para o Oboje Plus. Suas listas, dinheiro e datas vão com você.';

  @override
  String get guestAccountBodySettings =>
      'Suas listas, dinheiro e datas vão com você e continuam a salvo se você perder este celular.';

  @override
  String get guestDataTitle => 'Adicionar o que você anotou neste celular?';

  @override
  String get guestDataBody =>
      'Esta conta já tem um espaço. Podemos adicionar nele suas listas, dinheiro e datas. Todos no espaço vão ver.';

  @override
  String guestDataMoneyStays(String currency) {
    return 'Suas despesas e receitas não podem ser adicionadas porque esse espaço usa $currency. Elas serão excluídas.';
  }

  @override
  String get guestDataBring => 'Adicionar';

  @override
  String get guestDataLeave => 'Excluir';

  @override
  String get guestDataLeaveConfirmBody =>
      'O que você anotou neste celular antes de entrar será excluído. Não dá para desfazer.';

  @override
  String get settingsGuestTitle => 'Ainda sem conta';

  @override
  String get settingsGuestHint =>
      'Tudo está só neste celular. Crie uma conta para guardar com segurança e compartilhar.';

  @override
  String get settingsGuestAccount => 'Criar conta ou entrar';

  @override
  String get settingsGuestErase => 'Excluir tudo deste celular';

  @override
  String get settingsGuestEraseTitle => 'Excluir tudo?';

  @override
  String get settingsGuestEraseBody =>
      'Suas listas, dinheiro e datas serão excluídos deste celular. Não existe cópia em nenhum outro lugar.';

  @override
  String get settingsGuestEraseConfirm => 'Excluir';

  @override
  String get bringDataTitle =>
      'Levar suas listas, dinheiro e datas para o espaço compartilhado?';

  @override
  String get bringDataBody =>
      'Tudo o que você adicionou no seu espaço passa para o compartilhado e vocês dois veem. Ou comece do zero: suas listas, dinheiro e datas ficam guardados à parte e voltam se vocês um dia se desconectarem.';

  @override
  String get bringDataBring => 'Levar';

  @override
  String get bringDataFresh => 'Começar do zero';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsProfileSection => 'PERFIL';

  @override
  String get settingsPartnerSection => 'PARCEIRO(A)';

  @override
  String get settingsInvitePartner => 'Convidar parceiro(a)';

  @override
  String get settingsInvitePartnerHint =>
      'Compartilhe um código para planejarem juntos';

  @override
  String get settingsPartnershipSection => 'CONEXÃO';

  @override
  String get settingsSpaceSection => 'SEU ESPAÇO';

  @override
  String get settingsAccountSection => 'CONTA';

  @override
  String get settingsAppearanceSection => 'APARÊNCIA';

  @override
  String get settingsLegalSection => 'JURÍDICO';

  @override
  String get settingsTerms => 'Termos de uso';

  @override
  String get settingsPrivacy => 'Política de privacidade';

  @override
  String get settingsAnalytics => 'Compartilhar dados de uso anônimos';

  @override
  String get settingsAnalyticsHint =>
      'Ajuda a ver quais recursos são usados. Sem anúncios, nada do que você escreve e sem ID do dispositivo.';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get settingsHaptics => 'Vibração';

  @override
  String get settingsPhoneCalendars => 'Calendários do celular';

  @override
  String get settingsPhoneCalendarsHint =>
      'Mostre os eventos dos calendários do seu celular junto com os compartilhados. Eles ficam só neste celular e nunca são compartilhados.';

  @override
  String get settingsPhoneCalendarsDenied =>
      'O Oboje não consegue ver seus calendários. Você pode permitir isso nos ajustes do celular quando quiser.';

  @override
  String get settingsPhoneCalendarsOpenSettings => 'Abrir ajustes';

  @override
  String get settingsPhoneCalendarsPick => 'Calendários a mostrar';

  @override
  String get settingsPhoneCalendarsNone =>
      'Nenhum calendário encontrado neste celular.';

  @override
  String get phoneExport => 'Adicionar os eventos do Oboje ao meu calendário';

  @override
  String get phoneExportHint =>
      'Seus eventos aparecem no calendário do celular e ficam sincronizados nos dois sentidos.';

  @override
  String get phoneExportExplainerTitle =>
      'Seus eventos do Oboje, no seu calendário';

  @override
  String get phoneExportExplainerShared =>
      'O Oboje adiciona os eventos compartilhados de vocês, e os seus “Só eu”, a um calendário deste celular. Os eventos “Só eu” da outra pessoa continuam privados.';

  @override
  String get phoneExportExplainerBothWays =>
      'Mude lá o título, a hora ou o local e o Oboje atualiza para os dois. Se você excluir um evento lá, ele também é excluído no Oboje, com um momento para desfazer.';

  @override
  String get phoneExportExplainerOff =>
      'Desligue quando quiser e o Oboje retira os eventos dele do seu calendário.';

  @override
  String get phoneExportContinue => 'Continuar';

  @override
  String get phoneExportPickTitle => 'Escolha um calendário';

  @override
  String get phoneExportNewCalendar => 'Novo calendário “Oboje”';

  @override
  String get phoneExportNewCalendarHint => 'Mantém os eventos do Oboje juntos';

  @override
  String get phoneExportNewCalendarLocal => 'Só neste celular';

  @override
  String get phoneExportUseCalendar => 'Usar este calendário';

  @override
  String get phoneExportCreateFailed =>
      'Este celular não conseguiu criar um calendário novo. Escolha um dos seus.';

  @override
  String get phoneExportUnavailable =>
      'Esse calendário não aceita eventos novos. Escolha outro.';

  @override
  String get phoneExportAccountLocal => 'Neste celular';

  @override
  String get phoneExportAccountOther => 'Outros';

  @override
  String phoneExportStatus(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
    );
    return 'Calendário: $name · $_temp0';
  }

  @override
  String phoneExportSynced(String time) {
    return 'sincronizado $time';
  }

  @override
  String get phoneExportSyncing => 'Sincronizando…';

  @override
  String get phoneExportSyncNow => 'Sincronizar agora';

  @override
  String get phoneExportChangeHint => 'Escolher outro calendário';

  @override
  String get phoneExportPausedMassDelete =>
      'Em pausa: muitos eventos do Oboje sumiram do seu calendário de uma vez. Nada foi excluído no Oboje.';

  @override
  String get phoneExportPausedCalendarMissing =>
      'Em pausa: o calendário que o Oboje usava não existe mais. Escolha outro para continuar.';

  @override
  String get phoneExportPausedPermission =>
      'Em pausa: o Oboje não consegue mais acessar seu calendário.';

  @override
  String get phoneExportResume => 'Adicionar de novo';

  @override
  String get phoneExportChooseCalendar => 'Escolher um calendário';

  @override
  String get phoneExportAllowAccess => 'Permitir acesso';

  @override
  String get phoneExportPlusLapsed =>
      'Aguardando o Plus. Seus eventos ficam no calendário como estão.';

  @override
  String get phoneExportNeedsAccess =>
      'O Oboje precisa de acesso total aos seus calendários para adicionar eventos. Você pode permitir isso nos ajustes do celular.';

  @override
  String get phoneExportRemoved =>
      'Os eventos do Oboje foram retirados do seu calendário.';

  @override
  String phoneExportDeletedInPhone(String title) {
    return '“$title” foi excluído no calendário do celular';
  }

  @override
  String get phoneExportBannerTitle => 'Sincronização do calendário em pausa';

  @override
  String get phoneExportBannerReview => 'Ver';

  @override
  String get fromYourPhone => 'Do seu celular';

  @override
  String get deviceEventOpen => 'Abrir no Calendário';

  @override
  String get deviceEventNoTitle => '(Sem título)';

  @override
  String get deviceEventReadOnlyNote =>
      'Só você vê isto. Edite no app Calendário.';

  @override
  String get settingsDisconnect => 'Desconectar';

  @override
  String settingsDisconnectConfirmTitle(String name) {
    return 'Desconectar de $name?';
  }

  @override
  String get settingsDisconnectConfirmBody =>
      'As listas, despesas e eventos compartilhados ficam para trás e não serão mais mostrados a nenhum de vocês. Cada um volta para o seu próprio espaço.';

  @override
  String get settingsCancel => 'Cancelar';

  @override
  String settingsConnectedSince(String date) {
    return 'Conexão desde $date';
  }

  @override
  String get settingsCurrencyLabel => 'Moeda';

  @override
  String get settingsSignOut => 'Sair';

  @override
  String get settingsSignOutUnsyncedTitle =>
      'Sair com alterações sem sincronizar?';

  @override
  String settingsSignOutUnsyncedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count alterações não foram sincronizadas e serão perdidas se você sair.',
      one: '$count alteração não foi sincronizada e será perdida se você sair.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSignOutAnyway => 'Sair mesmo assim';

  @override
  String get settingsDeleteAccount => 'Excluir conta';

  @override
  String get settingsDeleteAccountTitle => 'Excluir sua conta?';

  @override
  String settingsDeleteAccountBody(String appName) {
    return 'Isso exclui permanentemente sua conta do $appName e seu perfil, e desconecta você de todos os dispositivos. Não dá para desfazer.\n\nO seu parceiro fica com o espaço que vocês dividiam, com todas as listas, o dinheiro e as datas, como dele. O que era só seu é apagado.\n\nAlterações que ainda não foram sincronizadas podem ser perdidas.';
  }

  @override
  String settingsDeleteAccountBodySolo(String appName) {
    return 'Isso exclui permanentemente sua conta do $appName e seu perfil, e desconecta você de todos os dispositivos. Não dá para desfazer.\n\nSuas listas, despesas, eventos e anexos são excluídos em até 30 dias.\n\nAlterações que ainda não foram sincronizadas podem ser perdidas.';
  }

  @override
  String settingsDeleteAccountTypeHint(String phrase) {
    return 'Digite $phrase para confirmar';
  }

  @override
  String get settingsDeleteAccountPhrase => 'EXCLUIR';

  @override
  String get settingsDeleteAccountConfirm => 'Excluir minha conta';

  @override
  String get settingsDeleteAccountOffline =>
      'Você está offline. Conecte-se à internet para excluir sua conta. Nada foi excluído.';

  @override
  String get settingsDeleteAccountFailed =>
      'Não foi possível excluir sua conta. Nada foi excluído. Tente novamente.';

  @override
  String settingsVersion(String version) {
    return 'Oboje $version';
  }

  @override
  String get description => 'Descrição';

  @override
  String get descriptionHint => 'Adicione notas, tamanho, cor…';

  @override
  String get link => 'Link';

  @override
  String get linkHint => 'Cole um link';

  @override
  String get copied => 'Copiado';

  @override
  String get dueDate => 'Prazo';

  @override
  String get noDueDate => 'Sem prazo';

  @override
  String get estimatedCost => 'Custo estimado';

  @override
  String get assignedTo => 'Responsável';

  @override
  String get assigneeMe => 'Você';

  @override
  String get assigneePartner => 'Parceiro(a)';

  @override
  String get formerPartner => 'Ex-parceiro(a)';

  @override
  String get assigneeNobody => 'Ninguém';

  @override
  String get markPurchased => 'Marcar como comprado';

  @override
  String get purchased => 'Comprado';

  @override
  String get undoPurchase => 'Desfazer';

  @override
  String get purchasedSnack => 'Adicionado às suas compras';

  @override
  String get addExpense => 'Adicionar despesa';

  @override
  String get save => 'Salvar';

  @override
  String get quickAddItemTitle => 'Adicionar item';

  @override
  String get add => 'Adicionar';

  @override
  String get comingSoon => 'Em breve';

  @override
  String get createListFirst => 'Crie uma lista primeiro';

  @override
  String itemAddedTo(String list) {
    return 'Adicionado a $list';
  }

  @override
  String get addTransactionTitle => 'Adicionar lançamento';

  @override
  String get addIncome => 'Adicionar receita';

  @override
  String get addToFund => 'Guardar no cofrinho';

  @override
  String get withdrawFromFund => 'Retirar';

  @override
  String get saveChanges => 'Salvar alterações';

  @override
  String get closeLabel => 'Fechar';

  @override
  String get deleteTransactionAction => 'Excluir lançamento';

  @override
  String get deleteTransactionConfirmTitle => 'Excluir este lançamento?';

  @override
  String get deleteTransactionConfirmBody =>
      'Ele será removido para vocês dois.';

  @override
  String get discardExpenseTitle => 'Descartar esta despesa?';

  @override
  String get discardEntryTitle => 'Descartar este lançamento?';

  @override
  String get discardEventTitle => 'Descartar este evento?';

  @override
  String get discardEntryBody => 'O que você digitou será perdido.';

  @override
  String get discardAction => 'Descartar';

  @override
  String get keepEditingAction => 'Continuar editando';

  @override
  String get numpadDecimal => 'Separador decimal';

  @override
  String get titleFieldHint => 'Para quê?';

  @override
  String chipPaidBy(String name) {
    return 'Pago por $name';
  }

  @override
  String get chipPaidByYou => 'Pago por você';

  @override
  String get paidByYou => 'pago por você';

  @override
  String get chipDateYesterday => 'Ontem';

  @override
  String get chipDatePick => 'Escolher data';

  @override
  String get chipDone => 'Pronto';

  @override
  String get chipPaidByTitle => 'Pago por';

  @override
  String get chipDateTitle => 'Data';

  @override
  String get chipCategoryTitle => 'Categoria';

  @override
  String get chipFundTitle => 'Cofrinho';

  @override
  String amountSemanticsEmpty(String currency) {
    return 'Valor, zero $currency';
  }

  @override
  String amountSemanticsWhole(int whole, String currency) {
    return 'Valor, $whole $currency';
  }

  @override
  String amountSemanticsFraction(
    int whole,
    String currency,
    int fraction,
    String unit,
  ) {
    return 'Valor, $whole $currency e $fraction $unit';
  }

  @override
  String get fractionUnitCents => 'centavos';

  @override
  String get fractionUnitThousandths => 'milésimos';

  @override
  String get typeExpense => 'Despesa';

  @override
  String get typeIncome => 'Receita';

  @override
  String get typeFund => 'Cofrinho';

  @override
  String get payerMe => 'Você';

  @override
  String get payerShared => 'Compartilhado';

  @override
  String get today => 'Hoje';

  @override
  String get note => 'Nota';

  @override
  String get noteHint => 'Adicione uma nota';

  @override
  String get receipt => 'Comprovante';

  @override
  String get addReceipt => 'Adicionar comprovante';

  @override
  String get hasReceipt => 'Tem comprovante';

  @override
  String get chooseCategory => 'Escolha uma categoria';

  @override
  String get chooseFund => 'Escolha um cofrinho';

  @override
  String get transactionSaved => 'Lançamento salvo';

  @override
  String get editTransactionTitle => 'Editar lançamento';

  @override
  String get transactionDeleted => 'Lançamento excluído';

  @override
  String get financeTitle => 'Dinheiro';

  @override
  String monthSpend(String month) {
    return 'GASTOS DE $month';
  }

  @override
  String get segmentTransactions => 'Lançamentos';

  @override
  String get segmentFunds => 'Cofrinhos';

  @override
  String get filterAll => 'Todos';

  @override
  String get todayLabel => 'HOJE';

  @override
  String get yesterdayLabel => 'ONTEM';

  @override
  String paidBy(String name) {
    return 'pago por $name';
  }

  @override
  String get newFund => 'Novo cofrinho';

  @override
  String get editFund => 'Editar cofrinho';

  @override
  String get deleteFund => 'Excluir cofrinho';

  @override
  String get fundNotEmpty =>
      'Retire todo o saldo antes de excluir este cofrinho.';

  @override
  String get fundInUse => 'Este cofrinho é usado por uma regra recorrente';

  @override
  String get insufficientFunds => 'Saldo insuficiente neste cofrinho.';

  @override
  String availableBalance(String amount) {
    return 'Disponível: $amount';
  }

  @override
  String get fundName => 'Nome do cofrinho';

  @override
  String get fundTarget => 'Valor da meta';

  @override
  String get fundDeadlineLabel => 'Prazo';

  @override
  String get fundGoalTitle => 'Meta';

  @override
  String get fundGoalOptional => 'Opcional';

  @override
  String get fundIconTitle => 'Ícone';

  @override
  String get fundByTitle => 'Até';

  @override
  String get fundClear => 'Limpar';

  @override
  String fundSaveMonthly(String amount, String month) {
    return 'Guarde $amount por mês para chegar lá até $month';
  }

  @override
  String get fundDatePassed => 'A data da meta já passou';

  @override
  String fundDeadline(String date) {
    return 'até $date';
  }

  @override
  String fundOf(String current, String target) {
    return '$current de $target';
  }

  @override
  String get goalReached => 'Meta atingida';

  @override
  String toGo(String amount) {
    return 'Faltam $amount';
  }

  @override
  String get fundBalanceLabel => 'SALDO';

  @override
  String get deposit => 'Guardar';

  @override
  String get withdraw => 'Retirar';

  @override
  String get history => 'Histórico';

  @override
  String get emptyFundsTitle => 'Nenhum cofrinho ainda';

  @override
  String get emptyFundsBody =>
      'Crie um para começar a juntar dinheiro para algo, juntos.';

  @override
  String get emptyFundsBodySolo =>
      'Crie um para começar a juntar dinheiro para algo.';

  @override
  String get recurringTitle => 'Recorrentes';

  @override
  String get newRecurring => 'Nova recorrência';

  @override
  String get editRecurring => 'Editar recorrência';

  @override
  String get frequencyWeekly => 'Semanal';

  @override
  String get frequencyMonthly => 'Mensal';

  @override
  String get frequencyYearly => 'Anual';

  @override
  String nextRun(String date) {
    return 'próxima: $date';
  }

  @override
  String get firstRun => 'Primeira vez';

  @override
  String get ruleDeleted => 'Regra excluída';

  @override
  String get emptyRecurringTitle => 'Nenhuma regra recorrente ainda';

  @override
  String get emptyRecurringBody =>
      'Crie uma para as contas e transferências que se repetem toda semana, mês ou ano.';

  @override
  String get recurringSubscription => 'Assinatura';

  @override
  String get recurringSubscriptionHint => 'Streaming, apps, mensalidades';

  @override
  String get recurringSectionSubscriptions => 'Assinaturas';

  @override
  String get recurringSectionBills => 'Contas';

  @override
  String get recurringSectionIncome => 'Renda e economia';

  @override
  String get recurringEveryMonth => 'Sai todo mês';

  @override
  String recurringPerMonth(String amount) {
    return '$amount por mês';
  }

  @override
  String recurringPerYear(String amount) {
    return '$amount por ano';
  }

  @override
  String recurringSubscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assinaturas',
      one: '1 assinatura',
    );
    return '$_temp0';
  }

  @override
  String get recurringDueToday => 'hoje';

  @override
  String get recurringDueTomorrow => 'amanhã';

  @override
  String recurringDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'em $count dias',
      one: 'em 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get recurringPaused => 'Pausada';

  @override
  String recurringEntryActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ativas',
      one: '1 ativa',
    );
    return '$_temp0';
  }

  @override
  String get recurringEntryEmpty => 'Adicione aluguel, assinaturas…';

  @override
  String get categoriesTitle => 'Categorias';

  @override
  String get categoryName => 'Nome da categoria';

  @override
  String get newCategory => 'Nova categoria';

  @override
  String get renameCategory => 'Renomear categoria';

  @override
  String get categoryInUse =>
      'Esta categoria é usada em um lançamento e não pode ser excluída.';

  @override
  String get categoryDeleted => 'Categoria excluída';

  @override
  String get kindExpense => 'Despesa';

  @override
  String get kindIncome => 'Receita';

  @override
  String get cancel => 'Cancelar';

  @override
  String get calendarTitle => 'Agenda';

  @override
  String get todayGroup => 'HOJE';

  @override
  String get thisWeekGroup => 'ESTA SEMANA';

  @override
  String get laterGroup => 'MAIS TARDE';

  @override
  String get earlier => 'Anteriores';

  @override
  String get allDay => 'Dia inteiro';

  @override
  String get newEvent => 'Novo evento';

  @override
  String get editEvent => 'Editar evento';

  @override
  String get eventTitleHint => 'Título do evento';

  @override
  String get location => 'Local';

  @override
  String get locationHint => 'Local';

  @override
  String get reminder => 'Lembrete';

  @override
  String get reminderNone => 'Nenhum';

  @override
  String get reminder15m => '15 min';

  @override
  String get reminder1h => '1 hora';

  @override
  String get reminder1d => '1 dia';

  @override
  String get reminder1w => '1 semana';

  @override
  String get noReminder => 'Sem lembrete';

  @override
  String remindBefore(String label) {
    return 'Lembrar $label antes';
  }

  @override
  String reminderBody(String label, String time) {
    return 'em $label · $time';
  }

  @override
  String get pinCountdown => 'Fixar contagem regressiva no Início';

  @override
  String get showCountdownOnHome => 'Mostrar contagem regressiva no Início';

  @override
  String get deleteEvent => 'Excluir evento';

  @override
  String deleteEventConfirm(String title) {
    return 'Excluir \"$title\"? Isso não pode ser desfeito.';
  }

  @override
  String get eventDeleted => 'Evento excluído';

  @override
  String deleteRepeatingEventConfirm(String title) {
    return 'Excluir \"$title\" e todas as repetições? Ainda não dá para abrir exceções, então a série inteira será excluída. Isso não pode ser desfeito.';
  }

  @override
  String get eventEnds => 'Termina';

  @override
  String get eventEndDate => 'Data de término';

  @override
  String get eventEndTime => 'Hora de término';

  @override
  String get eventEndError => 'O término precisa ser depois do início.';

  @override
  String get repeat => 'Repetir';

  @override
  String get repeatNever => 'Nunca';

  @override
  String get repeatDaily => 'Diariamente';

  @override
  String get repeatWeekly => 'Semanalmente';

  @override
  String get repeatEveryTwoWeeks => 'A cada 2 semanas';

  @override
  String get repeatMonthly => 'Mensalmente';

  @override
  String get repeatYearly => 'Anualmente';

  @override
  String get repeatUntil => 'Até';

  @override
  String get repeatUntilDate => 'Data final';

  @override
  String get repeatUntilError =>
      'A data final é anterior à primeira ocorrência.';

  @override
  String get repeatSeriesNote => 'As alterações valem para a série inteira.';

  @override
  String repeatsUntil(String rule, String date) {
    return '$rule até $date';
  }

  @override
  String get eventWhatsHappening => 'O que vem por aí?';

  @override
  String get addEvent => 'Adicionar evento';

  @override
  String get eventChipDate => 'Data';

  @override
  String get eventChipTime => 'Hora';

  @override
  String get eventChipMore => 'Mais';

  @override
  String get eventMoreTitle => 'Mais';

  @override
  String get eventPinned => 'Fixado';

  @override
  String get eventAudienceTogether => 'Juntos';

  @override
  String get eventAudienceJustMe => 'Só eu';

  @override
  String get eventPersonalYou => 'Só você';

  @override
  String eventPersonalPartner(String name) {
    return 'Só $name';
  }

  @override
  String get tomorrow => 'Amanhã';

  @override
  String get thisWeekend => 'Neste fim de semana';

  @override
  String get nextWeek => 'Semana que vem';

  @override
  String get eventStarts => 'Começa';

  @override
  String get eventLastDay => 'Último dia';

  @override
  String get durationHalfHour => '30 min';

  @override
  String get durationOneHour => '1 hora';

  @override
  String get durationTwoHours => '2 horas';

  @override
  String get durationEvening => 'A noite toda';

  @override
  String get durationNoEnd => 'Sem fim';

  @override
  String get repeatEveryDay => 'Todo dia';

  @override
  String get repeatEveryWeek => 'Toda semana';

  @override
  String get repeatEveryTwoWeeksPhrase => 'A cada 2 semanas';

  @override
  String get repeatEveryMonth => 'Todo mês';

  @override
  String get repeatEveryYear => 'Todo ano';

  @override
  String eventSummaryRepeat(String rule, String when) {
    return '$rule · a partir de $when';
  }

  @override
  String eventSummaryUntil(String summary, String date) {
    return '$summary · até $date';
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
    return 'Quando: $summary. Toque para mudar a data.';
  }

  @override
  String reminderChipValue(String label) {
    return '$label antes';
  }

  @override
  String get calendarWeek => 'Semana';

  @override
  String get calendarMonth => 'Mês';

  @override
  String get calendarToday => 'Hoje';

  @override
  String get calendarNothingThisDay => 'Nada planejado neste dia';

  @override
  String calendarDayLabel(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '$count evento',
      zero: 'nenhum evento',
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
      other: '$days dias',
      one: '$days dia',
      zero: 'Hoje',
    );
    return 'FIXADO · $_temp0';
  }

  @override
  String get seeAll => 'Ver tudo';

  @override
  String get homeActiveLists => 'Listas ativas';

  @override
  String get homeUpcoming => 'Próximos';

  @override
  String get homeRecentActivity => 'Atividade recente';

  @override
  String homeSpentTogether(String month) {
    return 'Gasto juntos em $month';
  }

  @override
  String homeSpent(String month) {
    return 'Gasto em $month';
  }

  @override
  String get homeInviteTitle => 'Feito para dois';

  @override
  String get homeInviteBody =>
      'Convide a outra pessoa e compartilhe tudo o que você adicionou aqui.';

  @override
  String get homeInviteAction => 'Convidar';

  @override
  String get homeInviteDismiss => 'Fechar';

  @override
  String homeExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count despesas',
      one: '1 despesa',
    );
    return '$_temp0';
  }

  @override
  String activityAddedItem(String name, String item, String list) {
    return '$name adicionou $item em $list';
  }

  @override
  String activityAddedItems(String name, int count, String list) {
    return '$name adicionou $count itens em $list';
  }

  @override
  String activityCheckedItem(String name, String item, String list) {
    return '$name marcou $item em $list';
  }

  @override
  String activityCheckedItems(String name, int count, String list) {
    return '$name marcou $count itens em $list';
  }

  @override
  String checkedByCaption(String name) {
    return 'por $name';
  }

  @override
  String activityLoggedExpense(String name, String amount) {
    return '$name registrou $amount';
  }

  @override
  String activityLoggedExpenseIn(String name, String amount, String category) {
    return '$name registrou $amount · $category';
  }

  @override
  String activityAddedEvent(String name, String title, String date) {
    return '$name adicionou $title em $date';
  }

  @override
  String partnerActive(String name, String ago) {
    return 'Atividade de $name: $ago';
  }

  @override
  String partnerJoined(String name) {
    return '$name entrou';
  }

  @override
  String get partnerJoinedGeneric => 'A outra pessoa entrou';

  @override
  String partnerDeletedAccount(String name) {
    return '$name excluiu a conta. Suas listas, seu dinheiro e suas datas continuam aqui.';
  }

  @override
  String get partnerDeletedAccountGeneric =>
      'Seu parceiro excluiu a conta. Suas listas, seu dinheiro e suas datas continuam aqui.';

  @override
  String get pinHintTitle => 'Fixe um evento';

  @override
  String get pinHintBody =>
      'Fixe uma data na Agenda e ela aparece aqui como contagem regressiva.';

  @override
  String get openCalendar => 'Abrir Agenda';

  @override
  String get relativeJustNow => 'agora há pouco';

  @override
  String relativeMinutesAgo(int count) {
    return 'há $count min';
  }

  @override
  String relativeHoursAgo(int count) {
    return 'há $count h';
  }

  @override
  String get relativeYesterday => 'ontem';

  @override
  String relativeDaysAgo(int count) {
    return 'há $count dias';
  }

  @override
  String get splashOffline =>
      'Não foi possível acessar o servidor. Tentando de novo…';

  @override
  String get splashRetry => 'Tentar de novo';

  @override
  String countdownDaysShort(int days) {
    return '$days d';
  }

  @override
  String get countdownTomorrow => 'Amanhã';

  @override
  String get pinnedLabel => 'Fixado';

  @override
  String get syncDone => 'Sincronizado';

  @override
  String get budget => 'Orçamento';

  @override
  String get budgetOptional => 'Orçamento (opcional)';

  @override
  String get budgetNone => 'Sem orçamento';

  @override
  String get budgetSet => 'Definir orçamento';

  @override
  String get budgetEdit => 'Editar orçamento';

  @override
  String get budgetRemove => 'Remover orçamento';

  @override
  String get budgetSpentSoFar => 'Gasto até agora';

  @override
  String budgetOf(String spent, String budget) {
    return '$spent de $budget';
  }

  @override
  String budgetRemaining(String amount) {
    return 'Restam $amount';
  }

  @override
  String budgetOverBy(String amount) {
    return '$amount acima do orçamento';
  }

  @override
  String budgetSemantics(
    String budget,
    String spent,
    String planned,
    String status,
  ) {
    return 'Orçamento $budget. $spent gastos, $planned planejados. $status';
  }

  @override
  String get delete => 'Excluir';

  @override
  String get doneAction => 'Pronto';

  @override
  String get swipeDeleteHint => 'Deslize para a esquerda para excluir';

  @override
  String get deleteItemConfirmTitle => 'Excluir este item?';

  @override
  String get deleteItemConfirmBody => 'Ele será removido para vocês dois.';

  @override
  String get deleteConfirmBodySolo => 'Isso será removido.';

  @override
  String get itemSaved => 'Salvo';

  @override
  String get itemTitleHint => 'Item';

  @override
  String get itemNotesHint => 'Adicione notas';

  @override
  String get chipPrice => 'Preço';

  @override
  String get chipPriceRemove => 'Remover preço';

  @override
  String get chipAssignee => 'Responsável';

  @override
  String get chipLink => 'Link';

  @override
  String get dueTomorrow => 'Amanhã';

  @override
  String get dueThisWeekend => 'Fim de semana';

  @override
  String get dueNextWeek => 'Semana que vem';

  @override
  String get dueCalendar => 'Escolher data';

  @override
  String get dueDateTitle => 'Prazo';

  @override
  String get assigneeTitle => 'Responsável';

  @override
  String get linkTitle => 'Link';

  @override
  String get settingsLanguageSection => 'IDIOMA';

  @override
  String get settingsLanguageSystem => 'Idioma do aparelho';

  @override
  String get onboardingTitle => 'Vamos configurar o espaço de vocês';

  @override
  String get onboardingShoppingList => 'Comece uma lista de compras';

  @override
  String get onboardingExpense => 'Registre uma despesa compartilhada';

  @override
  String get onboardingExpenseSolo => 'Registre uma despesa';

  @override
  String get onboardingEvent => 'Adicione uma data para lembrar';

  @override
  String get onboardingSkip => 'Pular por enquanto';

  @override
  String get onboardingShoppingListName => 'Compras';

  @override
  String settingsCurrencyChangeTitle(String code) {
    return 'Mudar a moeda para $code?';
  }

  @override
  String settingsCurrencyChangeBody(String name) {
    return 'Vocês dois verão os valores em $name. Os valores existentes não são convertidos.';
  }

  @override
  String settingsCurrencyChangeBodySolo(String name) {
    return 'Os valores serão exibidos em $name. Os valores existentes não são convertidos.';
  }

  @override
  String get settingsCurrencyChangeConfirm => 'Mudar';

  @override
  String get settingsCurrencyOffline =>
      'Você está offline. Conecte-se à internet para mudar a moeda.';

  @override
  String get oftenAdded => 'Adicionados com frequência';

  @override
  String get startShopping => 'Começar compras';

  @override
  String shoppingProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get shoppingInCart => 'No carrinho';

  @override
  String get shoppingAllDone => 'Tudo pronto';

  @override
  String get shoppingAllDoneBody => 'Está tudo no carrinho.';

  @override
  String get shoppingFinish => 'Finalizar';

  @override
  String get logAsExpense => 'Registrar como despesa';

  @override
  String listExpenseNote(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '$count item',
    );
    return '$name · $_temp0';
  }

  @override
  String get expenseLogged => 'Despesa registrada';

  @override
  String get clearTickedItems => 'Limpar itens marcados';

  @override
  String itemsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens removidos',
      one: '$count item removido',
    );
    return '$_temp0';
  }

  @override
  String get shoppingEmpty => 'Nada mais para comprar';

  @override
  String get overviewEntryTitle => 'Resumo de gastos';

  @override
  String get overviewEntrySubtitle => 'Por categoria e por quem pagou';

  @override
  String get overviewTitle => 'Gastos';

  @override
  String get overviewTotalCaption => 'TOTAL GASTO';

  @override
  String get overviewFirstMonth => 'Primeiro mês';

  @override
  String overviewLess(String amount, String month) {
    return '$amount a menos que em $month';
  }

  @override
  String overviewMore(String amount, String month) {
    return '$amount a mais que em $month';
  }

  @override
  String overviewSame(String month) {
    return 'Igual a $month';
  }

  @override
  String get overviewByCategory => 'Por categoria';

  @override
  String get overviewUncategorized => 'Sem categoria';

  @override
  String get overviewWhoPaid => 'Quem pagou';

  @override
  String overviewYouPaid(String amount) {
    return 'Você pagou $amount';
  }

  @override
  String overviewPartnerPaid(String name, String amount) {
    return '$name pagou $amount';
  }

  @override
  String overviewSharedPaid(String amount) {
    return 'Compartilhado $amount';
  }

  @override
  String get overviewDaily => 'Ritmo diário';

  @override
  String overviewEmptyTitle(String month) {
    return 'Nenhum gasto em $month';
  }

  @override
  String get overviewEmptyBody => 'Adicione uma despesa e ela aparece aqui.';

  @override
  String get overviewPrevMonth => 'Mês anterior';

  @override
  String get overviewNextMonth => 'Próximo mês';

  @override
  String overviewCategorySemantics(String name, int percent) {
    return '$name $percent por cento';
  }

  @override
  String overviewChartSemantics(String summary) {
    return 'Gastos por categoria: $summary';
  }

  @override
  String overviewDailySemantics(int day) {
    return 'Gastos diários, maior no dia $day';
  }

  @override
  String get shortcutAddToList => 'Adicionar à lista';

  @override
  String get shortcutLogExpense => 'Registrar despesa';

  @override
  String get shortcutAddEvent => 'Adicionar evento';

  @override
  String get shortcutStartShopping => 'Começar compras';

  @override
  String deepLinkItemAdded(String item, String list) {
    return '$item adicionado a $list';
  }

  @override
  String get widgetWhenToday => 'Hoje';

  @override
  String get widgetWhenTomorrow => 'Amanhã';

  @override
  String widgetWhenInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Em $count dias',
      one: 'Em $count dia',
    );
    return '$_temp0';
  }

  @override
  String get widgetNoUpcoming => 'Nenhuma data próxima';

  @override
  String get widgetNoUpcomingHint => 'Planejem algo juntos.';

  @override
  String get widgetNoUpcomingHintSolo => 'Adicione uma data para vê-la aqui.';

  @override
  String get widgetNotPaired => 'Sem conexão ainda';

  @override
  String get widgetNoLists => 'Nenhuma lista ainda';

  @override
  String get widgetListDone => 'Nada mais para comprar';

  @override
  String widgetMore(int count) {
    return '+$count';
  }

  @override
  String pushPrimerTitle(String name) {
    return 'Receber um aviso quando $name adicionar algo?';
  }

  @override
  String get pushPrimerTitleNoName =>
      'Receber um aviso quando a outra pessoa adicionar algo?';

  @override
  String get pushPrimerBody =>
      'Avisamos sobre listas, despesas e planos compartilhados. Você escolhe o quê e pode definir horários de silêncio.';

  @override
  String get pushPrimerAccept => 'Ativar';

  @override
  String get pushPrimerDecline => 'Agora não';

  @override
  String get pushToastOpen => 'Abrir';

  @override
  String get settingsNotificationsSection => 'NOTIFICAÇÕES';

  @override
  String get notifEnabled => 'Notificações';

  @override
  String get notifLists => 'Mudanças nas listas';

  @override
  String get notifExpenses => 'Despesas';

  @override
  String get notifCalendar => 'Agenda';

  @override
  String get notifQuietHours => 'Horário de silêncio';

  @override
  String get notifQuietFrom => 'De';

  @override
  String get notifQuietTo => 'Até';

  @override
  String get notifQuietHint => 'Sem notificações entre esses horários.';

  @override
  String get notifSystemOff =>
      'As notificações do Oboje estão desativadas nos ajustes do celular. Você pode permitir lá quando quiser.';

  @override
  String get plusHeroSubtitle => 'para os dois';

  @override
  String get plusHeroSubtitleSolo =>
      'para você, e para o seu parceiro quando entrar';

  @override
  String get plusBadge => 'Plus';

  @override
  String get plusBenefitsTitle => 'O que está incluído';

  @override
  String get plusBenefitPhotos => 'Fotos nos itens e recibos';

  @override
  String get plusBenefitBudgets => 'Orçamentos de listas e categorias';

  @override
  String get plusBenefitOverview =>
      'Resumo de despesas, tendências e exportação CSV';

  @override
  String get plusBenefitGoals => 'Mais de uma meta de poupança';

  @override
  String get plusBenefitWidgets => 'Widgets na tela inicial';

  @override
  String get plusBenefitPhoneCalendars =>
      'Sincronização nos dois sentidos com o calendário do celular';

  @override
  String get plusBenefitAppIcons => 'Ícones de app alternativos';

  @override
  String get plusPlanYearly => 'Anual';

  @override
  String get plusPlanMonthly => 'Mensal';

  @override
  String get plusSavePercent => 'Economize 37%';

  @override
  String plusPricePerYear(String price) {
    return '$price/ano';
  }

  @override
  String plusPricePerMonth(String price) {
    return '$price/mês';
  }

  @override
  String get plusPlaceholderYearlyPrice => '€29,99';

  @override
  String get plusPlaceholderMonthlyPrice => '€3,99';

  @override
  String get plusStartTrial => 'Começar teste gratuito de 7 dias';

  @override
  String get plusComingSoon => 'Em breve';

  @override
  String get plusRestore => 'Restaurar compras';

  @override
  String get plusSmallPrint =>
      'A assinatura renova automaticamente até você cancelar. Você pode cancelar a qualquer momento nos ajustes da App Store ou do Google Play.';

  @override
  String get plusTerms => 'Termos';

  @override
  String get plusPrivacy => 'Privacidade';

  @override
  String get plusReassurance => 'Uma assinatura cobre os dois parceiros';

  @override
  String get plusReassuranceSolo =>
      'Quando seu parceiro entrar, o Plus cobre os dois';

  @override
  String get plusNoticeUnavailable => 'As compras ainda não estão disponíveis.';

  @override
  String get plusNoticeRestored => 'Compras restauradas.';

  @override
  String get plusNoticeNothingToRestore => 'Nada para restaurar.';

  @override
  String get plusNoticeFailed => 'Algo deu errado. Tente novamente.';

  @override
  String get plusSubscribe => 'Assinar';

  @override
  String get plusNoticeNetwork =>
      'Sem conexão. Verifique a internet e tente novamente.';

  @override
  String get plusNoticeNotAllowed =>
      'As compras não são permitidas neste dispositivo ou conta.';

  @override
  String get plusNoticePending => 'Sua compra aguarda aprovação.';

  @override
  String plusSettingsActiveUntil(String date) {
    return 'Ativo até $date';
  }

  @override
  String get plusSettingsFree => 'Grátis';

  @override
  String get plusGoalLockedHint =>
      'Uma segunda meta de poupança faz parte do Oboje Plus';

  @override
  String get widgetLocked => 'Desbloquear com Oboje Plus';

  @override
  String get monthlyBudgetTitle => 'Orçamento deste mês';

  @override
  String get monthlyBudgetEmptyPrompt => 'Definir um limite mensal';

  @override
  String get monthlyBudgetSheetTitle => 'Limite mensal';

  @override
  String get monthlyBudgetRemove => 'Remover limite';

  @override
  String monthlyBudgetOfLimit(String limit) {
    return 'de $limit';
  }

  @override
  String monthlyBudgetLeft(String amount) {
    return 'Restam $amount';
  }

  @override
  String monthlyBudgetOver(String amount) {
    return '$amount acima';
  }

  @override
  String monthlyBudgetDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias',
      one: 'Falta 1 dia',
    );
    return '$_temp0';
  }

  @override
  String monthlyBudgetPerDay(String amount) {
    return '≈ $amount por dia';
  }

  @override
  String monthlyBudgetLeftThisMonth(String amount) {
    return 'Restam $amount este mês';
  }

  @override
  String monthlyBudgetLeftAfterThis(String amount) {
    return 'Restam $amount depois disto';
  }

  @override
  String monthlyBudgetOverTheLimit(String amount) {
    return '$amount acima do limite';
  }

  @override
  String get monthlyBudgetOffline =>
      'Você está offline. Conecte-se à internet para atualizar o limite mensal.';

  @override
  String monthlyBudgetSemantics(String spent, String limit, String status) {
    return 'Orçamento deste mês: $spent gastos de $limit, $status';
  }

  @override
  String get settingsAboutSection => 'SOBRE';

  @override
  String get whatsNewTitle => 'Novidades';

  @override
  String whatsNewSheetTitle(String version) {
    return 'Novidades na $version';
  }

  @override
  String get whatsNewGotIt => 'Entendi';

  @override
  String whatsNewVersionLabel(String version) {
    return 'Versão $version';
  }

  @override
  String get whatsNew110CalendarSyncTitle =>
      'Sincronizado com o calendário do celular';

  @override
  String get whatsNew110CalendarSyncBody =>
      'Os eventos compartilhados vão para o calendário que você escolher, e as alterações feitas lá voltam para o Oboje.';

  @override
  String get whatsNew110MoneyToolsTitle => 'Dinheiro mais claro';

  @override
  String get whatsNew110MoneyToolsBody =>
      'Orçamentos por categoria com aviso aos 80% e 100%, tendências ao longo dos meses e exportação CSV.';

  @override
  String get whatsNew110ReceiptArchiveTitle => 'Arquivo de comprovantes';

  @override
  String get whatsNew110ReceiptArchiveBody =>
      'Todos os comprovantes em um só lugar, com a data da garantia e um lembrete um mês antes de ela acabar.';

  @override
  String get whatsNew110BudgetTitle => 'Limite mensal de gastos';

  @override
  String get whatsNew110BudgetBody =>
      'Defina um limite mensal em Dinheiro e veja quanto resta enquanto registra despesas.';

  @override
  String get whatsNew110ReceiptTitle => 'Escanear recibos';

  @override
  String get whatsNew110ReceiptBody =>
      'Fotografe um recibo para preencher o valor e a data; a foto fica salva com a despesa.';

  @override
  String get whatsNew110ScanListTitle => 'Escanear lista de compras';

  @override
  String get whatsNew110ScanListBody =>
      'Fotografe uma lista escrita à mão e os itens vão direto para a sua lista.';

  @override
  String get whatsNew110CalendarWidgetsTitle => 'Widgets da agenda';

  @override
  String get whatsNew110CalendarWidgetsBody =>
      'A próxima data em um widget pequeno, ou a semana seguinte em um maior.';

  @override
  String get whatsNew110WeeklyCheckInTitle => 'Check-in semanal';

  @override
  String get whatsNew110WeeklyCheckInBody =>
      'Um resumo rápido da semana de vocês, todo domingo.';

  @override
  String get whatsNew110MomentsTitle => 'Pequenos obrigados e resumo do mês';

  @override
  String get whatsNew110MomentsBody =>
      'Envie um obrigado rápido e veja no resumo mensal o que vocês fizeram juntos.';

  @override
  String get whatsNew110CalendarFixesTitle => 'Correções na agenda';

  @override
  String get whatsNew110CalendarFixesBody =>
      'Os eventos mantêm a data que você escolheu e as contagens regressivas estão certas.';

  @override
  String get widgetNothingPlanned => 'Nada planejado';

  @override
  String get widgetAddDateHint => 'Adicionar uma data';

  @override
  String get thanksAction => 'Obrigado';

  @override
  String get thanksDone => 'Agradecido';

  @override
  String activityThankedYou(String name, String what) {
    return '$name agradeceu a você por $what';
  }

  @override
  String activityThankedYouPlain(String name) {
    return '$name agradeceu a você';
  }

  @override
  String get notifThanks => 'Agradecimentos';

  @override
  String recapTitleTogether(String month) {
    return 'Vocês em $month';
  }

  @override
  String recapTitleSolo(String month) {
    return 'Você em $month';
  }

  @override
  String get recapCardSubtitle => 'Veja como foi';

  @override
  String get recapCardSubtitleSolo => 'Veja como foi';

  @override
  String get recapDismiss => 'Ocultar resumo';

  @override
  String get recapIntroBody => 'Veja o que vocês dois fizeram.';

  @override
  String get recapIntroBodySolo => 'Um olhar para trás só para você.';

  @override
  String recapDatesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'compromissos na agenda',
      one: 'compromisso na agenda',
    );
    return '$_temp0';
  }

  @override
  String recapTickedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'itens marcados',
      one: 'item marcado',
    );
    return '$_temp0';
  }

  @override
  String recapListsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'listas concluídas',
      one: 'lista concluída',
    );
    return '$_temp0';
  }

  @override
  String get recapSpentTogether => 'gastos juntos';

  @override
  String get recapSpent => 'gastos';

  @override
  String get recapWhereItWent => 'Para onde foi';

  @override
  String recapChangeLess(int percent) {
    return '$percent% menos que no mês anterior';
  }

  @override
  String recapChangeMore(int percent) {
    return '$percent% mais que no mês anterior';
  }

  @override
  String get recapChangeSame => 'Quase o mesmo que no mês anterior';

  @override
  String recapGoalAt(String name, int percent) {
    return '$name está em $percent%';
  }

  @override
  String recapGoalSaved(String amount) {
    return '$amount guardados no mês';
  }

  @override
  String recapGoalReached(String name) {
    return 'Meta alcançada: $name';
  }

  @override
  String recapThanksLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'agradecimentos trocados',
      one: 'agradecimento trocado',
    );
    return '$_temp0';
  }

  @override
  String recapHighlightBusiestWeek(String range) {
    return 'A semana mais movimentada foi $range';
  }

  @override
  String recapHighlightTopList(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return 'Mais marcada: $name ($_temp0)';
  }

  @override
  String get recapYou => 'Você';

  @override
  String get recapDone => 'Concluir';

  @override
  String get goalCelebrationTitle => 'Meta alcançada!';

  @override
  String goalCelebrationBody(String name) {
    return 'Vocês alcançaram $name juntos.';
  }

  @override
  String goalCelebrationBodySolo(String name) {
    return 'Você alcançou $name.';
  }

  @override
  String get goalCelebrationButton => 'Ótimo';

  @override
  String get checkinCardTitle => 'A semana de vocês';

  @override
  String get checkinCardTitleSolo => 'Sua semana';

  @override
  String get checkinCardBody =>
      'Olhe para a semana que passou e para a próxima. Leva só dois minutos.';

  @override
  String get checkinCardAction => 'Começar';

  @override
  String get checkinSkip => 'Pular';

  @override
  String get checkinLoadError =>
      'Não foi possível montar sua semana. Tente de novo daqui a pouco.';

  @override
  String get checkinSectionGoals => 'Metas de economia';

  @override
  String get checkinWeekHeadline => 'Veja a semana de vocês';

  @override
  String get checkinWeekHeadlineSolo => 'Veja sua semana';

  @override
  String checkinEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos',
      one: '1 evento',
    );
    return '$_temp0 no calendário';
  }

  @override
  String checkinMore(int count) {
    return '+$count mais';
  }

  @override
  String checkinTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens concluídos',
      one: '1 item concluído',
    );
    return '$_temp0';
  }

  @override
  String checkinTickedSplit(int me, int partner, String name) {
    return 'Você: $me · $name: $partner';
  }

  @override
  String checkinAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens novos adicionados',
      one: '1 item novo adicionado',
    );
    return '$_temp0';
  }

  @override
  String checkinMoneyHeadline(String amount) {
    return '$amount gastos esta semana';
  }

  @override
  String checkinMoneyExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count despesas',
      one: '1 despesa',
    );
    return 'em $_temp0';
  }

  @override
  String checkinMoneyTop(String category, String amount) {
    return 'Maior categoria: $category ($amount)';
  }

  @override
  String checkinBudgetLeft(String amount, String month, String perDay) {
    return 'Restam $amount para o resto de $month, ≈ $perDay por dia';
  }

  @override
  String checkinBudgetLeftOnly(String amount, String month) {
    return 'Restam $amount para o resto de $month';
  }

  @override
  String checkinBudgetOver(String amount, String month) {
    return '$amount acima do limite de $month';
  }

  @override
  String checkinBudgetUsedUp(String month) {
    return 'O limite de $month foi atingido';
  }

  @override
  String get checkinGoalsHeadline => 'Como estão suas metas';

  @override
  String checkinGoalDelta(String amount) {
    return '$amount esta semana';
  }

  @override
  String checkinGoalProgress(int percent) {
    return '$percent% alcançado';
  }

  @override
  String get checkinGoalReached => 'Meta alcançada';

  @override
  String get checkinGoalCrossed => 'Alcançada esta semana';

  @override
  String get checkinAheadHeadline => 'Uma olhada na semana que vem';

  @override
  String get checkinAheadEvents => 'Eventos';

  @override
  String get checkinAheadPayments => 'Pagamentos a vencer';

  @override
  String get checkinAheadItems => 'Itens com prazo';

  @override
  String get checkinQuietTitle => 'Uma semana tranquila';

  @override
  String get checkinQuietBody =>
      'Não há muito a contar, e está tudo bem. Aproveite a calma.';

  @override
  String get checkinDoneTitle => 'Tudo em dia';

  @override
  String get checkinDoneBody => 'Até domingo que vem.';

  @override
  String get checkinNotificationTitle => 'A semana de vocês está pronta';

  @override
  String get checkinNotificationTitleSolo => 'Sua semana está pronta';

  @override
  String get checkinNotificationBody =>
      'Reserve dois minutos para olhar para trás e para a frente.';

  @override
  String get notifWeeklyCheckin => 'Check-in semanal aos domingos';

  @override
  String get plusBenefitScan => 'Escanear comprovantes e listas';

  @override
  String get plusBenefitReceipts =>
      'Arquivo de comprovantes e lembretes de garantia';

  @override
  String get scanReceiptAction => 'Escanear comprovante';

  @override
  String get scanListAction => 'Escanear uma lista';

  @override
  String get scanReading => 'Lendo…';

  @override
  String get scanReceiptFilledBoth =>
      'Valor e data preenchidos a partir do comprovante. Confira antes de salvar.';

  @override
  String get scanReceiptFilledAmount =>
      'Valor preenchido a partir do comprovante. Confira antes de salvar.';

  @override
  String get scanReceiptNoTotal =>
      'Não encontramos o total no comprovante. Digite o valor; a foto fica guardada com a despesa.';

  @override
  String get scanListNoItems =>
      'Não encontramos itens na foto. Tente uma foto mais nítida.';

  @override
  String get scanListReviewTitle => 'Itens encontrados';

  @override
  String get scanListReviewHint => 'Edite ou desmarque o que você não precisa.';

  @override
  String scanListAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count itens',
      one: 'Adicionar 1 item',
    );
    return '$_temp0';
  }

  @override
  String get scanFeedbackQuestion => 'A leitura acertou?';

  @override
  String get scanFeedbackThanks => 'Obrigado por nos contar!';

  @override
  String get scanFeedbackGood => 'Sim, acertou';

  @override
  String get scanFeedbackBad => 'Não, errou';

  @override
  String get scanFeedbackAddComment => 'Adicionar um comentário';

  @override
  String get scanFeedbackEditComment => 'Editar comentário';

  @override
  String get scanFeedbackCommentTitle => 'Conte mais';

  @override
  String get scanFeedbackCommentHint =>
      'O que deu certo ou errado? A loja, a letra, o idioma…';

  @override
  String get scanFeedbackSend => 'Enviar';

  @override
  String get receiptAttachFailed =>
      'Salvo, mas não foi possível anexar a foto do comprovante.';

  @override
  String get receiptPhotoLoadFailed =>
      'Não foi possível carregar esta foto. Verifique a conexão e tente novamente.';

  @override
  String get receiptsTitle => 'Comprovantes';

  @override
  String get receiptsSearchHint => 'Buscar comprovantes';

  @override
  String get receiptsAllMonths => 'Todos os meses';

  @override
  String get receiptsMonthPickerTitle => 'Filtrar por mês';

  @override
  String get receiptsEmptyTitle => 'Nenhum comprovante ainda';

  @override
  String get receiptsEmptyBody =>
      'As fotos que você anexar às despesas ou tirar ao escanear um comprovante aparecem aqui.';

  @override
  String get receiptsFilteredEmptyTitle => 'Nenhum comprovante encontrado';

  @override
  String get receiptsFilteredEmptyBody => 'Tente limpar a busca ou os filtros.';

  @override
  String get receiptsClearFilters => 'Limpar filtros';

  @override
  String get receiptsOpenExpense => 'Abrir despesa';

  @override
  String get warrantiesTitle => 'Garantias';

  @override
  String allWarrantiesRow(int count) {
    return 'Todas as garantias ($count)';
  }

  @override
  String get allWarrantiesTitle => 'Todas as garantias';

  @override
  String get warrantiesActiveSection => 'Ativas';

  @override
  String get warrantiesExpiredSection => 'Vencidas';

  @override
  String get warrantyEndsToday => 'Termina hoje';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias',
      one: 'Falta 1 dia',
    );
    return '$_temp0';
  }

  @override
  String warrantyMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count meses',
      one: 'Falta 1 mês',
    );
    return '$_temp0';
  }

  @override
  String warrantyYearsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count anos',
      one: 'Falta 1 ano',
    );
    return '$_temp0';
  }

  @override
  String get warrantyExpired => 'Vencida';

  @override
  String get warrantyChip => 'Garantia';

  @override
  String warrantyUntil(String date) {
    return 'Garantia até $date';
  }

  @override
  String get warrantyPickerTitle => 'Garantia';

  @override
  String get warrantyPreset1Year => '1 ano';

  @override
  String get warrantyPreset2Years => '2 anos';

  @override
  String get warrantyPreset3Years => '3 anos';

  @override
  String get warrantyPickDate => 'Escolher data';

  @override
  String get warrantyRemove => 'Remover garantia';

  @override
  String get warrantyNotificationTitle => 'Garantia perto do fim';

  @override
  String warrantyNotificationBody(String title, String date) {
    return 'A garantia de $title termina em $date';
  }

  @override
  String get categoryActionRename => 'Renomear';

  @override
  String get categoryActionSetBudget => 'Definir orçamento mensal';

  @override
  String get categoryActionEditBudget => 'Editar orçamento mensal';

  @override
  String get categoryActionDelete => 'Excluir';

  @override
  String categoryBudgetSheetTitle(String category) {
    return 'Orçamento para $category';
  }

  @override
  String get categoryBudgetRemove => 'Remover orçamento';

  @override
  String get categoryBudgetsTitle => 'Orçamentos por categoria';

  @override
  String get categoryBudgetsSeeAll => 'Ver tudo';

  @override
  String categoryBudgetPreviewLeft(String category, String amount) {
    return '$category: $amount disponíveis este mês';
  }

  @override
  String categoryBudgetPreviewLeftAfter(String category, String amount) {
    return '$category: $amount disponíveis depois disto';
  }

  @override
  String categoryBudgetPreviewOver(String category, String amount) {
    return '$category: $amount acima';
  }

  @override
  String get categoryBudgetAlertTitle => 'Alerta de orçamento';

  @override
  String categoryBudgetAlert80(String category) {
    return '$category: 80% do orçamento deste mês usado';
  }

  @override
  String categoryBudgetAlert100(String category) {
    return '$category: 100% do orçamento deste mês atingido';
  }

  @override
  String get notifBudgetAlerts => 'Alertas de orçamento';

  @override
  String get trendsTitle => 'Tendências';

  @override
  String get trendsRange6 => '6 meses';

  @override
  String get trendsRange12 => '12 meses';

  @override
  String get trendsAllCategories => 'Todas';

  @override
  String trendsMoreThanAverage(String amount, int months) {
    return '$amount acima da média de $months meses';
  }

  @override
  String trendsLessThanAverage(String amount, int months) {
    return '$amount abaixo da média de $months meses';
  }

  @override
  String trendsSameAsAverage(int months) {
    return 'Exatamente na média de $months meses';
  }

  @override
  String trendsAverageLabel(String amount) {
    return 'Méd. $amount';
  }

  @override
  String trendsEmptyCaption(int months) {
    return 'Sem despesas nos últimos $months meses';
  }

  @override
  String trendsBarSemantics(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get exportTransactionsAction => 'Exportar lançamentos';

  @override
  String get exportRangeThisMonth => 'Este mês';

  @override
  String get exportRangeLast3Months => 'Últimos 3 meses';

  @override
  String get exportRangeThisYear => 'Este ano';

  @override
  String get exportRangeEverything => 'Tudo';

  @override
  String get exportFailed =>
      'Não foi possível criar o arquivo de exportação. Tente novamente.';

  @override
  String get csvColDate => 'Data';

  @override
  String get csvColType => 'Tipo';

  @override
  String get csvColCategory => 'Categoria';

  @override
  String get csvColNote => 'Título / Nota';

  @override
  String get csvColAmount => 'Valor';

  @override
  String get csvColCurrency => 'Moeda';

  @override
  String get csvColPaidBy => 'Pago por';

  @override
  String get csvColFund => 'Cofrinho';

  @override
  String get csvColReceipt => 'Recibo';

  @override
  String get csvColWarrantyUntil => 'Garantia até';

  @override
  String get csvTypeExpense => 'Despesa';

  @override
  String get csvTypeIncome => 'Receita';

  @override
  String get csvTypeFundDeposit => 'Depósito no cofrinho';

  @override
  String get csvTypeFundWithdrawal => 'Retirada do cofrinho';

  @override
  String get csvYes => 'Sim';

  @override
  String get csvNo => 'Não';

  @override
  String get trendsTooNewCaption =>
      'Sua tendência vai se completando com os meses';

  @override
  String get phoneExportNewCalendarNotGoogle =>
      'Não aparece no Google Agenda. Para vê-los lá, escolha uma agenda do Google abaixo.';

  @override
  String phoneExportNotInGoogle(String name) {
    return 'Os eventos do Oboje vão para “$name”, que o Google Agenda não mostra. Use uma agenda do Google para vê-los lá também.';
  }

  @override
  String get phoneExportMoveToGoogle => 'Usar uma agenda do Google';

  @override
  String get calendarSyncTooltip => 'Sincronizar com sua agenda';

  @override
  String get calendarSyncSheetTitle => 'Sincronização da agenda';

  @override
  String get calendarSyncSheetHint =>
      'Mostre as agendas do celular no Oboje e adicione os eventos do Oboje ao Google, iCloud ou outra agenda deste celular. As alterações feitas lá voltam para o Oboje.';
}
