// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a pt locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'pt';

  static String m0(name) =>
      "Foi encontrado um rascunho não salvo de ${name}. Recuperá-lo?";

  static String m1(date) => "Última modificação: ${date}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "abort": MessageLookupByLibrary.simpleMessage("Abortar"),
    "about": MessageLookupByLibrary.simpleMessage("Sobre"),
    "aboutPrivacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Política de privacidade",
    ),
    "aboutTermsOfUse": MessageLookupByLibrary.simpleMessage("Termos de uso"),
    "aboutWebsite": MessageLookupByLibrary.simpleMessage(
      "Site: robol.it/xournalpp",
    ),
    "aboutXournal": MessageLookupByLibrary.simpleMessage("Sobre o Xournal++"),
    "aboutXournalMobileEdition": MessageLookupByLibrary.simpleMessage(
      "Sobre o Xournal++ Mobile",
    ),
    "addPage": MessageLookupByLibrary.simpleMessage("Adicionar página"),
    "alsoDeleteFile": MessageLookupByLibrary.simpleMessage(
      "Excluir também o arquivo do dispositivo (não pode ser desfeito)",
    ),
    "annotationMarginsCreate": MessageLookupByLibrary.simpleMessage(
      "Criar cópia",
    ),
    "annotationMarginsDescription": MessageLookupByLibrary.simpleMessage(
      "Cria um caderno separado com espaço adicional à direita de cada página. As notas existentes continuam editáveis; os estilos de papel estendem-se à margem.",
    ),
    "annotationMarginsFailed": MessageLookupByLibrary.simpleMessage(
      "Não foi possível criar margens de anotação:",
    ),
    "annotationMarginsInvalidWidth": MessageLookupByLibrary.simpleMessage(
      "Indique 0–300% ou 0–500 mm (maior que zero).",
    ),
    "annotationMarginsMillimeters": MessageLookupByLibrary.simpleMessage(
      "Milímetros",
    ),
    "annotationMarginsPercent": MessageLookupByLibrary.simpleMessage(
      "Percentagem da largura da página",
    ),
    "annotationMarginsSaveBackground": MessageLookupByLibrary.simpleMessage(
      "Guardar o novo fundo PDF separadamente (para transferência)",
    ),
    "annotationMarginsTitle": MessageLookupByLibrary.simpleMessage(
      "Adicionar margens de anotação (experimental)",
    ),
    "annotationMarginsWebPdfUnsupported": MessageLookupByLibrary.simpleMessage(
      "As margens de anotação em PDF ainda não são suportadas na web.",
    ),
    "annotationMarginsWidth": MessageLookupByLibrary.simpleMessage(
      "Largura da margem direita",
    ),
    "apply": MessageLookupByLibrary.simpleMessage("Aplicar"),
    "areYouSureIHaveThePermissionAndAreYou":
        MessageLookupByLibrary.simpleMessage(
          ". Tem certeza de que tenho a permissão necessária? E tem certeza de que é um arquivo Xournal++?",
        ),
    "areYouSureToDeleteTheSelectedFileThisCannot":
        MessageLookupByLibrary.simpleMessage(
          "Remover este documento da lista de recentes? O arquivo permanecerá no dispositivo, a menos que você escolha excluí-lo.",
        ),
    "background": MessageLookupByLibrary.simpleMessage("Background"),
    "between1And": MessageLookupByLibrary.simpleMessage("Entre 1 e"),
    "cacheBrowse": MessageLookupByLibrary.simpleMessage("Cadernos em cache"),
    "cacheCheckpoint": MessageLookupByLibrary.simpleMessage(
      "Ponto de gravação local",
    ),
    "cacheClear": MessageLookupByLibrary.simpleMessage("Limpar cache"),
    "cacheClearConfirm": MessageLookupByLibrary.simpleMessage(
      "Eliminar todos os cadernos e PDFs em cache? Os rascunhos de recuperação serão mantidos.",
    ),
    "cacheEmpty": MessageLookupByLibrary.simpleMessage(
      "Não existem cadernos em cache.",
    ),
    "cacheIncomplete": MessageLookupByLibrary.simpleMessage(
      "Faltam alguns fundos PDF.",
    ),
    "cacheLimit": MessageLookupByLibrary.simpleMessage(
      "Limite de armazenamento da cache",
    ),
    "cacheLimitDescription": MessageLookupByLibrary.simpleMessage(
      "As cópias confirmadas mais antigas são removidas primeiro. As cópias de trabalho não guardadas são excluídas da limpeza automática da cache.",
    ),
    "cacheOpen": MessageLookupByLibrary.simpleMessage("Abrir cópia em cache"),
    "cacheOpenTitle": MessageLookupByLibrary.simpleMessage(
      "Abrir cópia em cache?",
    ),
    "cacheOverwrite": MessageLookupByLibrary.simpleMessage(
      "Substituir o original",
    ),
    "cacheOverwriteTitle": MessageLookupByLibrary.simpleMessage(
      "Substituir o original?",
    ),
    "cacheSaveCopy": MessageLookupByLibrary.simpleMessage("Guardar uma cópia"),
    "cacheSaved": MessageLookupByLibrary.simpleMessage(
      "Última versão confirmada",
    ),
    "cacheSetting": MessageLookupByLibrary.simpleMessage(
      "Cache local de cadernos",
    ),
    "cacheSettingDescription": MessageLookupByLibrary.simpleMessage(
      "Manter cópias locais de cadernos e fundos PDF para falhas do fornecedor. O espaço utilizado pode aumentar. Desativar mantém as cópias existentes até serem eliminadas.",
    ),
    "cacheUnavailable": MessageLookupByLibrary.simpleMessage(
      "A cache local não está disponível.",
    ),
    "cacheUnlimited": MessageLookupByLibrary.simpleMessage("Sem limite"),
    "cacheUnsaved": MessageLookupByLibrary.simpleMessage(
      "Inclui alterações não guardadas",
    ),
    "cacheUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Não foi possível atualizar a cópia local. A operação no fornecedor não foi afetada.",
    ),
    "cacheWarning": MessageLookupByLibrary.simpleMessage(
      "Está a editar uma cópia em cache. Pode estar desatualizada. Guardar na localização original pode substituir alterações mais recentes.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancelar"),
    "close": MessageLookupByLibrary.simpleMessage("Fechar"),
    "color": MessageLookupByLibrary.simpleMessage("Cor"),
    "confirmDelete": MessageLookupByLibrary.simpleMessage(
      "Esquecer documento recente",
    ),
    "copyErrorMessage": MessageLookupByLibrary.simpleMessage(
      "Copiar mensagem de erro",
    ),
    "couldNotFindBackgroundPdfSelectNewOne":
        MessageLookupByLibrary.simpleMessage(
          "Não foi possível encontrar o PDF de fundo. Selecione um novo",
        ),
    "delete": MessageLookupByLibrary.simpleMessage("Deletar"),
    "deleteNotebookConfirm": MessageLookupByLibrary.simpleMessage(
      "Excluir este caderno do armazenamento? Esta ação não pode ser desfeita aqui. Os rascunhos de recuperação serão mantidos. No Google Drive, o caderno será movido para a lixeira.",
    ),
    "deletePage": MessageLookupByLibrary.simpleMessage("Deletar página"),
    "dotted": MessageLookupByLibrary.simpleMessage("Pontilhado"),
    "doubleTapToChange": MessageLookupByLibrary.simpleMessage(
      "Clique duplo para mudar.",
    ),
    "drawStylusOnly": MessageLookupByLibrary.simpleMessage(
      "Desenhar apenas com caneta",
    ),
    "dropFilesToOpen": MessageLookupByLibrary.simpleMessage(
      "Arraste arquivos para abrir",
    ),
    "eraser": MessageLookupByLibrary.simpleMessage("Apagador"),
    "error": MessageLookupByLibrary.simpleMessage("Erro"),
    "errorLoadingFile": MessageLookupByLibrary.simpleMessage(
      "Erro carregando arquivo",
    ),
    "errorOpeningFile": MessageLookupByLibrary.simpleMessage(
      "Erro abrindo arquivo",
    ),
    "exportingPdf": MessageLookupByLibrary.simpleMessage("A exportar PDF..."),
    "fingerPanHint": MessageLookupByLibrary.simpleMessage(
      "O toque com o dedo desloca a página em vez de desenhar.",
    ),
    "fitWidth": MessageLookupByLibrary.simpleMessage("Ajustar à largura"),
    "forgetRecent": MessageLookupByLibrary.simpleMessage("Esquecer"),
    "forkedBy": MessageLookupByLibrary.simpleMessage(
      "Este código foi derivado por xournalpp_mobile do trabalho de @TheOneWithTheBraid e baseia-se sobretudo nele.",
    ),
    "googleDriveConnect": MessageLookupByLibrary.simpleMessage(
      "Conectar ao Google Drive",
    ),
    "googleDriveConnected": MessageLookupByLibrary.simpleMessage("Conectado"),
    "googleDrivePendingApproval": MessageLookupByLibrary.simpleMessage(
      "Indisponível até a aprovação da API pelo Google",
    ),
    "graph": MessageLookupByLibrary.simpleMessage("Gráfico"),
    "highlighter": MessageLookupByLibrary.simpleMessage("Marcador"),
    "home": MessageLookupByLibrary.simpleMessage("Início"),
    "imVerySorryButICouldntReadTheFile": MessageLookupByLibrary.simpleMessage(
      "Sinto muito, mas não pude ler o arquivo.",
    ),
    "image": MessageLookupByLibrary.simpleMessage("Imagem"),
    "importPdf": MessageLookupByLibrary.simpleMessage("Importar PDF"),
    "internalDelete": MessageLookupByLibrary.simpleMessage("Eliminar caderno"),
    "internalDeleteConfirm": MessageLookupByLibrary.simpleMessage(
      "Eliminar permanentemente este caderno interno e os seus fundos PDF guardados?",
    ),
    "internalPdfExternalTitle": MessageLookupByLibrary.simpleMessage(
      "Os fundos PDF não são copiados",
    ),
    "internalPdfExternalWarning": MessageLookupByLibrary.simpleMessage(
      "O armazenamento local guarda apenas o ficheiro do caderno. Poderá ser necessário localizar novamente os fundos PDF guardados em Interno. Mantenha o caderno interno ou guarde os PDFs originais separadamente.",
    ),
    "internalStorage": MessageLookupByLibrary.simpleMessage("Interno"),
    "invalidNotebookName": MessageLookupByLibrary.simpleMessage(
      "Digite um nome de caderno sem barras ou caracteres de controle.",
    ),
    "latexNotImplemented": MessageLookupByLibrary.simpleMessage(
      "LaTeX (não implementado)",
    ),
    "lined": MessageLookupByLibrary.simpleMessage("Com linhas"),
    "loadingFile": MessageLookupByLibrary.simpleMessage(
      "Carregando arquivo...",
    ),
    "localStorage": MessageLookupByLibrary.simpleMessage("Armazenamento local"),
    "mb": MessageLookupByLibrary.simpleMessage("MB"),
    "mobileEditionUnofficial": MessageLookupByLibrary.simpleMessage(
      "Aplicativo móvel oficial",
    ),
    "move": MessageLookupByLibrary.simpleMessage("Mover"),
    "moveCopyRetained": MessageLookupByLibrary.simpleMessage(
      "Cópia salva, mas não foi possível excluir o original. Ambas as cópias foram mantidas. Salvar agora atualiza o destino.",
    ),
    "moveFailed": MessageLookupByLibrary.simpleMessage(
      "Não foi possível mover o caderno. O original foi mantido. Escolha outro nome se o destino já existir.",
    ),
    "moveNeedsFreshSource": MessageLookupByLibrary.simpleMessage(
      "Reabra o original do armazenamento antes de mover ou renomear um caderno em cache.",
    ),
    "movePage": MessageLookupByLibrary.simpleMessage("Mover página"),
    "movePdfUnsafe": MessageLookupByLibrary.simpleMessage(
      "Este caderno usa fundos PDF armazenados. Mover para o armazenamento local manteria esses fundos dependentes do armazenamento original. Use Salvar como.",
    ),
    "moveTo": MessageLookupByLibrary.simpleMessage("Mover para…"),
    "newDocument": MessageLookupByLibrary.simpleMessage("Novo Documento"),
    "newFile": MessageLookupByLibrary.simpleMessage("Novo"),
    "newNotebook": MessageLookupByLibrary.simpleMessage("Novo caderno"),
    "newPageIndex": MessageLookupByLibrary.simpleMessage("Nova página índice"),
    "newTitle": MessageLookupByLibrary.simpleMessage("Novo título"),
    "nextcloudAddress": MessageLookupByLibrary.simpleMessage(
      "Endereço do servidor Nextcloud",
    ),
    "nextcloudCancelLogin": MessageLookupByLibrary.simpleMessage(
      "Cancelar login",
    ),
    "nextcloudChooseFolder": MessageLookupByLibrary.simpleMessage(
      "Escolher uma pasta",
    ),
    "nextcloudConnect": MessageLookupByLibrary.simpleMessage("Conectar"),
    "nextcloudDisconnect": MessageLookupByLibrary.simpleMessage("Desconectar"),
    "nextcloudNotConnected": MessageLookupByLibrary.simpleMessage(
      "Não conectado",
    ),
    "nextcloudParentFolder": MessageLookupByLibrary.simpleMessage(
      "Pasta superior",
    ),
    "nextcloudReplace": MessageLookupByLibrary.simpleMessage("Substituir"),
    "nextcloudReplaceMessage": MessageLookupByLibrary.simpleMessage(
      "Já existe um caderno com este nome. Substituí-lo?",
    ),
    "nextcloudReplaceTitle": MessageLookupByLibrary.simpleMessage(
      "Substituir caderno?",
    ),
    "nextcloudUseFolder": MessageLookupByLibrary.simpleMessage(
      "Usar esta pasta",
    ),
    "noFileSelected": MessageLookupByLibrary.simpleMessage(
      "Nenhum arquivo selecionado",
    ),
    "noRecentFiles": MessageLookupByLibrary.simpleMessage(
      "Nenhum arquivo recente.",
    ),
    "noSavedNotebooks": MessageLookupByLibrary.simpleMessage(
      "Ainda não há cadernos salvos.",
    ),
    "notImplemented": MessageLookupByLibrary.simpleMessage(
      " (Não implementado)",
    ),
    "notWorkingYet": MessageLookupByLibrary.simpleMessage(
      "Não está funcionando ainda.",
    ),
    "notebookActionUnavailable": MessageLookupByLibrary.simpleMessage(
      "O provedor de armazenamento está indisponível ou não suporta esta ação.",
    ),
    "notebookEditConflict": MessageLookupByLibrary.simpleMessage(
      "O caderno foi alterado no armazenamento. Guarde uma cópia separada para preservar ambas as versões.",
    ),
    "notebookMoved": MessageLookupByLibrary.simpleMessage("Caderno movido."),
    "okay": MessageLookupByLibrary.simpleMessage("Okay"),
    "open": MessageLookupByLibrary.simpleMessage("Abrir"),
    "openNavigation": MessageLookupByLibrary.simpleMessage("Abrir navegação"),
    "opening": MessageLookupByLibrary.simpleMessage("Abrindo"),
    "openingFile": MessageLookupByLibrary.simpleMessage("Abrindo arquivo"),
    "pageBackground": MessageLookupByLibrary.simpleMessage(
      "Background da página",
    ),
    "pdf": MessageLookupByLibrary.simpleMessage("PDF"),
    "pen": MessageLookupByLibrary.simpleMessage("Caneta"),
    "quota": MessageLookupByLibrary.simpleMessage("Cota"),
    "recentAllProviders": MessageLookupByLibrary.simpleMessage(
      "Todos os armazenamentos",
    ),
    "recentBackendUnavailable": MessageLookupByLibrary.simpleMessage(
      "O armazenamento não está disponível. Reconecte a conta e a pasta originais.",
    ),
    "recentClearFilters": MessageLookupByLibrary.simpleMessage(
      "Limpar filtros",
    ),
    "recentClearSearch": MessageLookupByLibrary.simpleMessage(
      "Limpar pesquisa",
    ),
    "recentFiles": MessageLookupByLibrary.simpleMessage("Arquivos recentes"),
    "recentNoMatches": MessageLookupByLibrary.simpleMessage(
      "Nenhum documento recente corresponde aos filtros.",
    ),
    "recentProviderFilter": MessageLookupByLibrary.simpleMessage(
      "Provedor de armazenamento",
    ),
    "recentProviderUnavailable": MessageLookupByLibrary.simpleMessage(
      "Indisponível",
    ),
    "recentSearch": MessageLookupByLibrary.simpleMessage(
      "Pesquisar título, caminho ou PDF de fundo",
    ),
    "recentSortAZ": MessageLookupByLibrary.simpleMessage("Título: A–Z"),
    "recentSortLabel": MessageLookupByLibrary.simpleMessage("Ordenar por"),
    "recentSortNewest": MessageLookupByLibrary.simpleMessage(
      "Modificação: mais recentes",
    ),
    "recentSortOldest": MessageLookupByLibrary.simpleMessage(
      "Modificação: mais antigos",
    ),
    "recentSortOpened": MessageLookupByLibrary.simpleMessage(
      "Abertos recentemente",
    ),
    "recentSortZA": MessageLookupByLibrary.simpleMessage("Título: Z–A"),
    "recoveryDiscard": MessageLookupByLibrary.simpleMessage(
      "Descartar rascunho",
    ),
    "recoveryLater": MessageLookupByLibrary.simpleMessage("Depois"),
    "recoveryLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Não foi possível verificar os rascunhos de recuperação.",
    ),
    "recoveryMessage": m0,
    "recoveryOpen": MessageLookupByLibrary.simpleMessage("Recuperar"),
    "recoverySaveFailed": MessageLookupByLibrary.simpleMessage(
      "Não foi possível salvar o rascunho de recuperação. Salve seu trabalho manualmente.",
    ),
    "recoveryTitle": MessageLookupByLibrary.simpleMessage(
      "Recuperar trabalho não salvo?",
    ),
    "removeSavedNotebook": MessageLookupByLibrary.simpleMessage(
      "Remover dos cadernos salvos",
    ),
    "renameFolderAccess": MessageLookupByLibrary.simpleMessage(
      "Selecione a pasta atual do caderno para permitir renomear. Selecionar outra pasta cancela a operação.",
    ),
    "renameNotebook": MessageLookupByLibrary.simpleMessage("Renomear"),
    "retrySourceDelete": MessageLookupByLibrary.simpleMessage(
      "Tentar excluir novamente",
    ),
    "ruled": MessageLookupByLibrary.simpleMessage("Com linhas e margem"),
    "safEditedCopy": MessageLookupByLibrary.simpleMessage(
      " (salvamento pendente)",
    ),
    "safOriginalCopy": MessageLookupByLibrary.simpleMessage(
      " (antes de salvar)",
    ),
    "safSaveFailed": MessageLookupByLibrary.simpleMessage(
      "O provedor de documentos não confirmou o salvamento. Cópias de recuperação estão armazenadas neste dispositivo. Reabra o aplicativo para recuperá-las e use Salvar como.",
    ),
    "save": MessageLookupByLibrary.simpleMessage("Salvar"),
    "saveAs": MessageLookupByLibrary.simpleMessage("Salvar como..."),
    "savedNotebooks": MessageLookupByLibrary.simpleMessage("Cadernos salvos"),
    "savingFile": MessageLookupByLibrary.simpleMessage("Salvando arquivo..."),
    "selectColor": MessageLookupByLibrary.simpleMessage("Selecionar cor"),
    "selectNotImplemented": MessageLookupByLibrary.simpleMessage(
      "Selecionar (não implementado)",
    ),
    "setDocumentTitle": MessageLookupByLibrary.simpleMessage(
      "Definir título do documento.",
    ),
    "settingsAppearanceSection": MessageLookupByLibrary.simpleMessage(
      "Aparência",
    ),
    "settingsCacheSection": MessageLookupByLibrary.simpleMessage("Cache"),
    "settingsCloudSection": MessageLookupByLibrary.simpleMessage(
      "Provedores de nuvem",
    ),
    "settingsDrawingSection": MessageLookupByLibrary.simpleMessage("Desenho"),
    "settingsTheme": MessageLookupByLibrary.simpleMessage("Tema"),
    "settingsThemeDark": MessageLookupByLibrary.simpleMessage("Escuro"),
    "settingsThemeLight": MessageLookupByLibrary.simpleMessage("Claro"),
    "settingsThemeSaveFailed": MessageLookupByLibrary.simpleMessage(
      "O tema foi aplicado, mas não pôde ser salvo.",
    ),
    "settingsThemeSystem": MessageLookupByLibrary.simpleMessage("Sistema"),
    "settingsTitle": MessageLookupByLibrary.simpleMessage("Configurações"),
    "shapeCircle": MessageLookupByLibrary.simpleMessage("Círculo"),
    "shapeEllipse": MessageLookupByLibrary.simpleMessage("Elipse"),
    "shapeLine": MessageLookupByLibrary.simpleMessage("Linha"),
    "shapeOutlineColor": MessageLookupByLibrary.simpleMessage(
      "Cor do contorno",
    ),
    "shapeRectangle": MessageLookupByLibrary.simpleMessage("Retângulo"),
    "shapeSquare": MessageLookupByLibrary.simpleMessage("Quadrado"),
    "shapes": MessageLookupByLibrary.simpleMessage("Formas"),
    "sharePage": MessageLookupByLibrary.simpleMessage("Compartilhar página..."),
    "sidebarLibrary": MessageLookupByLibrary.simpleMessage("Biblioteca"),
    "sidebarLocalDevice": MessageLookupByLibrary.simpleMessage(
      "Dispositivo local",
    ),
    "sidebarRecent": MessageLookupByLibrary.simpleMessage("Arquivos recentes"),
    "sidebarStorage": MessageLookupByLibrary.simpleMessage("Armazenamento"),
    "simplifyStrokes": MessageLookupByLibrary.simpleMessage(
      "Simplificar traços",
    ),
    "simplifyStrokesDescription": MessageLookupByLibrary.simpleMessage(
      "Reduzir pontos em novos traços para poupar espaço.",
    ),
    "sourceCode": MessageLookupByLibrary.simpleMessage("Código Fonte"),
    "stillSaving": MessageLookupByLibrary.simpleMessage(
      "Ainda a guardar. Mantenha o caderno aberto até a operação terminar.",
    ),
    "storageBackend": MessageLookupByLibrary.simpleMessage(
      "Local de armazenamento",
    ),
    "storageFolderOnboarding": MessageLookupByLibrary.simpleMessage(
      "Depois de conectar, você escolherá uma pasta. Os documentos devem estar nessa pasta ou em suas subpastas.",
    ),
    "strokeWidth": MessageLookupByLibrary.simpleMessage("Grossura da linha:"),
    "stylusPressureSensitivity": MessageLookupByLibrary.simpleMessage(
      "Sensibilidade à pressão da caneta",
    ),
    "stylusPressureSensitivityDescription":
        MessageLookupByLibrary.simpleMessage(
          "Ajustar a largura dos novos traços à pressão da caneta, quando disponível.",
        ),
    "successfullySaved": MessageLookupByLibrary.simpleMessage(
      "Salvo com sucesso",
    ),
    "successfullyShared": MessageLookupByLibrary.simpleMessage(
      "Compartilhado com sucesso",
    ),
    "textNotImplemented": MessageLookupByLibrary.simpleMessage(
      "Texto (não implementado)",
    ),
    "theFollowingErrorWasDetected": MessageLookupByLibrary.simpleMessage(
      "O seguinte erro foi detectado:",
    ),
    "thereWereNoMorePagesWeAddedOne": MessageLookupByLibrary.simpleMessage(
      "Não haviam mais páginas. Adicionamos uma.",
    ),
    "thumbnailSaveWarning": MessageLookupByLibrary.simpleMessage(
      "O caderno foi salvo, mas não foi possível atualizar sua miniatura.",
    ),
    "tool": MessageLookupByLibrary.simpleMessage("Ferramenta"),
    "toolboxNotImplementedYet": MessageLookupByLibrary.simpleMessage(
      "Caixa de ferramentas ainda não implementada.",
    ),
    "tools": MessageLookupByLibrary.simpleMessage("Ferramentas"),
    "undoLastOperation": MessageLookupByLibrary.simpleMessage(
      "Desfazer última operação",
    ),
    "unfortunatelyThereWasAnErrorSavingThisFile":
        MessageLookupByLibrary.simpleMessage(
          "Infelizmente houve um erro ao salvar este arquivo.",
        ),
    "used": MessageLookupByLibrary.simpleMessage("utilizado"),
    "whiteoutEraserNotImplemented": MessageLookupByLibrary.simpleMessage(
      "Borracha branca (ainda não implementada)",
    ),
    "workspaceCreate": MessageLookupByLibrary.simpleMessage("Criar caderno"),
    "workspaceEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "Crie seu primeiro caderno ou abra um documento existente para começar.",
    ),
    "workspaceEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Seu espaço de trabalho está pronto",
    ),
    "workspaceModified": m1,
    "workspaceOpen": MessageLookupByLibrary.simpleMessage("Abrir documento"),
    "workspaceRecents": MessageLookupByLibrary.simpleMessage(
      "Cadernos e documentos recentes",
    ),
    "workspaceSubtitle": MessageLookupByLibrary.simpleMessage(
      "Seus cadernos e documentos em um só lugar.",
    ),
    "workspaceTitle": MessageLookupByLibrary.simpleMessage(
      "Seu espaço de trabalho",
    ),
    "xournalMobileEditionIsAnUnofficialProjectTryingToMake":
        MessageLookupByLibrary.simpleMessage(
          "Xournal++ Mobile é um projeto que visa tornar as funcionalidades de Xournal++ e seus arquivos disponíveis em diferentes aparelhos.",
        ),
    "youDidNotSelectAnyFile": MessageLookupByLibrary.simpleMessage(
      "Você não selecionou nenhum arquivo.",
    ),
    "youveBeenRedirectedToTheLocalApp": MessageLookupByLibrary.simpleMessage(
      "Você foi redirecionado ao aplicativo local.",
    ),
    "zoomControls": MessageLookupByLibrary.simpleMessage("Zoom"),
    "zoomIn": MessageLookupByLibrary.simpleMessage("Aumentar zoom"),
    "zoomOut": MessageLookupByLibrary.simpleMessage("Diminuir zoom"),
  };
}
