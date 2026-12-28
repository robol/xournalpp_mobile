// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a de locale. All the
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
  String get localeName => 'de';

  static String m0(name) =>
      "Ein ungespeicherter Entwurf von ${name} wurde gefunden. Wiederherstellen?";

  static String m1(date) => "Zuletzt geändert: ${date}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "abort": MessageLookupByLibrary.simpleMessage("Abbrechen"),
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "aboutPrivacyPolicy": MessageLookupByLibrary.simpleMessage(
      "Datenschutzerklärung",
    ),
    "aboutTermsOfUse": MessageLookupByLibrary.simpleMessage(
      "Nutzungsbedingungen",
    ),
    "aboutWebsite": MessageLookupByLibrary.simpleMessage(
      "Website: robol.it/xournalpp",
    ),
    "aboutXournal": MessageLookupByLibrary.simpleMessage("Über Xournal++"),
    "aboutXournalMobileEdition": MessageLookupByLibrary.simpleMessage(
      "Über Xournal++ Mobile",
    ),
    "addPage": MessageLookupByLibrary.simpleMessage("Seite einfügen"),
    "alsoDeleteFile": MessageLookupByLibrary.simpleMessage(
      "Datei auch vom Gerät löschen (kann nicht rückgängig gemacht werden)",
    ),
    "annotationMarginsCreate": MessageLookupByLibrary.simpleMessage(
      "Kopie erstellen",
    ),
    "annotationMarginsDescription": MessageLookupByLibrary.simpleMessage(
      "Erstellt ein separates Notizbuch mit zusätzlichem Platz rechts auf jeder Seite. Bestehende Notizen bleiben bearbeitbar; das Papiermuster wird in den Rand erweitert.",
    ),
    "annotationMarginsFailed": MessageLookupByLibrary.simpleMessage(
      "Notizränder konnten nicht erstellt werden:",
    ),
    "annotationMarginsInvalidWidth": MessageLookupByLibrary.simpleMessage(
      "0–300 % oder 0–500 mm eingeben (größer als null).",
    ),
    "annotationMarginsMillimeters": MessageLookupByLibrary.simpleMessage(
      "Millimeter",
    ),
    "annotationMarginsPercent": MessageLookupByLibrary.simpleMessage(
      "Prozent der Seitenbreite",
    ),
    "annotationMarginsSaveBackground": MessageLookupByLibrary.simpleMessage(
      "Neues Hintergrund-PDF separat speichern (für den Austausch)",
    ),
    "annotationMarginsTitle": MessageLookupByLibrary.simpleMessage(
      "Notizränder hinzufügen (experimentell)",
    ),
    "annotationMarginsWebPdfUnsupported": MessageLookupByLibrary.simpleMessage(
      "PDF-Notizränder werden im Web noch nicht unterstützt.",
    ),
    "annotationMarginsWidth": MessageLookupByLibrary.simpleMessage(
      "Breite des rechten Randes",
    ),
    "apply": MessageLookupByLibrary.simpleMessage("Anwenden"),
    "areYouSureIHaveThePermissionAndAreYou":
        MessageLookupByLibrary.simpleMessage(
          " leider nicht lesen. Bist du dir sicher, dass ich dazu die Berechtigung habe, und, dass es eine richtige Xournal++ Datei ist?",
        ),
    "areYouSureToDeleteTheSelectedFileThisCannot":
        MessageLookupByLibrary.simpleMessage(
          "Dieses Dokument aus der Liste entfernen? Die Datei bleibt auf dem Gerät, sofern du sie nicht auch löschst.",
        ),
    "background": MessageLookupByLibrary.simpleMessage("Hintergrund"),
    "between1And": MessageLookupByLibrary.simpleMessage("Zwischen 1 und"),
    "cacheBrowse": MessageLookupByLibrary.simpleMessage(
      "Zwischengespeicherte Notizbücher",
    ),
    "cacheCheckpoint": MessageLookupByLibrary.simpleMessage(
      "Lokaler Speicherzeitpunkt",
    ),
    "cacheClear": MessageLookupByLibrary.simpleMessage("Cache leeren"),
    "cacheClearConfirm": MessageLookupByLibrary.simpleMessage(
      "Alle zwischengespeicherten Notizbücher und PDFs löschen? Wiederherstellungsentwürfe bleiben erhalten.",
    ),
    "cacheEmpty": MessageLookupByLibrary.simpleMessage(
      "Keine zwischengespeicherten Notizbücher verfügbar.",
    ),
    "cacheIncomplete": MessageLookupByLibrary.simpleMessage(
      "Einige PDF-Hintergründe fehlen.",
    ),
    "cacheLimit": MessageLookupByLibrary.simpleMessage(
      "Speicherlimit für den Cache",
    ),
    "cacheLimitDescription": MessageLookupByLibrary.simpleMessage(
      "Alte bestätigte Kopien werden zuerst entfernt. Ungespeicherte Arbeitskopien sind von der automatischen Cache-Bereinigung ausgenommen.",
    ),
    "cacheOpen": MessageLookupByLibrary.simpleMessage(
      "Zwischengespeicherte Kopie öffnen",
    ),
    "cacheOpenTitle": MessageLookupByLibrary.simpleMessage(
      "Zwischengespeicherte Kopie öffnen?",
    ),
    "cacheOverwrite": MessageLookupByLibrary.simpleMessage(
      "Original überschreiben",
    ),
    "cacheOverwriteTitle": MessageLookupByLibrary.simpleMessage(
      "Original überschreiben?",
    ),
    "cacheSaveCopy": MessageLookupByLibrary.simpleMessage("Kopie speichern"),
    "cacheSaved": MessageLookupByLibrary.simpleMessage(
      "Zuletzt bestätigte Version",
    ),
    "cacheSetting": MessageLookupByLibrary.simpleMessage(
      "Lokaler Notizbuch-Cache",
    ),
    "cacheSettingDescription": MessageLookupByLibrary.simpleMessage(
      "Lokale Kopien von Notizbüchern und PDF-Hintergründen für Speicherausfälle behalten. Der Speicherbedarf kann wachsen. Beim Ausschalten bleiben vorhandene Kopien bis zum Löschen erhalten.",
    ),
    "cacheUnavailable": MessageLookupByLibrary.simpleMessage(
      "Der lokale Cache ist nicht verfügbar.",
    ),
    "cacheUnlimited": MessageLookupByLibrary.simpleMessage("Unbegrenzt"),
    "cacheUnsaved": MessageLookupByLibrary.simpleMessage(
      "Enthält ungespeicherte Änderungen",
    ),
    "cacheUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Die lokale Kopie konnte nicht aktualisiert werden. Der Vorgang beim Speicheranbieter war nicht betroffen.",
    ),
    "cacheWarning": MessageLookupByLibrary.simpleMessage(
      "Du bearbeitest eine zwischengespeicherte Kopie. Sie ist möglicherweise veraltet. Beim Speichern am ursprünglichen Ort können neuere Änderungen überschrieben werden.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Abbrechen"),
    "close": MessageLookupByLibrary.simpleMessage("Schließen"),
    "color": MessageLookupByLibrary.simpleMessage("Farbe"),
    "confirmDelete": MessageLookupByLibrary.simpleMessage(
      "Zuletzt verwendetes Dokument entfernen",
    ),
    "copyErrorMessage": MessageLookupByLibrary.simpleMessage(
      "Fehlermeldung kopieren",
    ),
    "couldNotFindBackgroundPdfSelectNewOne":
        MessageLookupByLibrary.simpleMessage(
          "Die Hintergrund-PDF konnte nicht gefunden werden. Wähle eine neue aus",
        ),
    "delete": MessageLookupByLibrary.simpleMessage("Löschen"),
    "deleteNotebookConfirm": MessageLookupByLibrary.simpleMessage(
      "Dieses Notizbuch aus seinem Speicher löschen? Dies kann hier nicht rückgängig gemacht werden. Wiederherstellungsentwürfe bleiben erhalten. Google-Drive-Notizbücher werden in den Papierkorb verschoben.",
    ),
    "deletePage": MessageLookupByLibrary.simpleMessage("Seite löschen"),
    "dotted": MessageLookupByLibrary.simpleMessage("Gepunktet"),
    "doubleTapToChange": MessageLookupByLibrary.simpleMessage(
      "Doppelt tippen zum Ändern.",
    ),
    "drawStylusOnly": MessageLookupByLibrary.simpleMessage(
      "Nur mit Stift zeichnen",
    ),
    "dropFilesToOpen": MessageLookupByLibrary.simpleMessage(
      "Dateien zum Öffnen hier hinschieben",
    ),
    "eraser": MessageLookupByLibrary.simpleMessage("Radierer"),
    "error": MessageLookupByLibrary.simpleMessage("Fehler"),
    "errorLoadingFile": MessageLookupByLibrary.simpleMessage(
      "Fehler beim Öffnen der Datei",
    ),
    "errorOpeningFile": MessageLookupByLibrary.simpleMessage(
      "Fehler beim Öffnen der Datei",
    ),
    "exportingPdf": MessageLookupByLibrary.simpleMessage(
      "PDF wird exportiert...",
    ),
    "fingerPanHint": MessageLookupByLibrary.simpleMessage(
      "Mit dem Finger wird die Seite verschoben statt gezeichnet.",
    ),
    "fitWidth": MessageLookupByLibrary.simpleMessage("An Breite anpassen"),
    "forgetRecent": MessageLookupByLibrary.simpleMessage("Entfernen"),
    "forkedBy": MessageLookupByLibrary.simpleMessage(
      "Dieser Code wurde von xournalpp_mobile aus der Arbeit von @TheOneWithTheBraid abgeleitet und basiert weitgehend darauf.",
    ),
    "googleDriveConnect": MessageLookupByLibrary.simpleMessage(
      "Google Drive verbinden",
    ),
    "googleDriveConnected": MessageLookupByLibrary.simpleMessage("Verbunden"),
    "googleDrivePendingApproval": MessageLookupByLibrary.simpleMessage(
      "Bis zur Genehmigung der Google-API nicht verfügbar",
    ),
    "graph": MessageLookupByLibrary.simpleMessage("Zeichnen"),
    "highlighter": MessageLookupByLibrary.simpleMessage("Textmarker"),
    "home": MessageLookupByLibrary.simpleMessage("Startseite"),
    "imVerySorryButICouldntReadTheFile": MessageLookupByLibrary.simpleMessage(
      "Es tut mir Leid, aber ich konnte die Datei ",
    ),
    "image": MessageLookupByLibrary.simpleMessage("Bild"),
    "importPdf": MessageLookupByLibrary.simpleMessage("PDF importieren"),
    "internalDelete": MessageLookupByLibrary.simpleMessage("Notizbuch löschen"),
    "internalDeleteConfirm": MessageLookupByLibrary.simpleMessage(
      "Dieses interne Notizbuch und seine gespeicherten PDF-Hintergründe dauerhaft löschen?",
    ),
    "internalPdfExternalTitle": MessageLookupByLibrary.simpleMessage(
      "PDF-Hintergründe werden nicht kopiert",
    ),
    "internalPdfExternalWarning": MessageLookupByLibrary.simpleMessage(
      "Im lokalen Speicher wird nur die Notizbuchdatei gespeichert. In Intern gespeicherte PDF-Hintergründe müssen möglicherweise erneut gesucht werden. Behalte das interne Notizbuch oder die ursprünglichen PDFs separat.",
    ),
    "internalStorage": MessageLookupByLibrary.simpleMessage("Intern"),
    "invalidNotebookName": MessageLookupByLibrary.simpleMessage(
      "Geben Sie einen Notizbuchnamen ohne Schrägstriche oder Steuerzeichen ein.",
    ),
    "latexNotImplemented": MessageLookupByLibrary.simpleMessage(
      "LaTeX (nicht implementiert)",
    ),
    "lined": MessageLookupByLibrary.simpleMessage("Liniert"),
    "loadingFile": MessageLookupByLibrary.simpleMessage("Lade Datei..."),
    "localStorage": MessageLookupByLibrary.simpleMessage("Lokaler Speicher"),
    "mb": MessageLookupByLibrary.simpleMessage("MB"),
    "mobileEditionUnofficial": MessageLookupByLibrary.simpleMessage(
      "offizielle Mobil-App",
    ),
    "move": MessageLookupByLibrary.simpleMessage("Bewegen"),
    "moveCopyRetained": MessageLookupByLibrary.simpleMessage(
      "Kopie gespeichert, aber das Original konnte nicht gelöscht werden. Beide Kopien bleiben erhalten. Speichern aktualisiert jetzt das Ziel.",
    ),
    "moveFailed": MessageLookupByLibrary.simpleMessage(
      "Notizbuch konnte nicht verschoben werden. Das Original bleibt erhalten. Wählen Sie bei vorhandenem Ziel einen anderen Namen.",
    ),
    "moveNeedsFreshSource": MessageLookupByLibrary.simpleMessage(
      "Öffnen Sie das Original erneut aus seinem Speicher, bevor Sie ein zwischengespeichertes Notizbuch verschieben oder umbenennen.",
    ),
    "movePage": MessageLookupByLibrary.simpleMessage("Seite verschieben"),
    "movePdfUnsafe": MessageLookupByLibrary.simpleMessage(
      "Dieses Notizbuch verwendet gespeicherte PDF-Hintergründe. Beim Verschieben in den lokalen Speicher würden sie vom ursprünglichen Speicher abhängig bleiben. Verwenden Sie „Speichern unter“.",
    ),
    "moveTo": MessageLookupByLibrary.simpleMessage("Verschieben nach…"),
    "newDocument": MessageLookupByLibrary.simpleMessage("Neues Dokument"),
    "newFile": MessageLookupByLibrary.simpleMessage("Neu"),
    "newNotebook": MessageLookupByLibrary.simpleMessage("Neues Notizbuch"),
    "newPageIndex": MessageLookupByLibrary.simpleMessage(
      "Neue Position der Seite",
    ),
    "newTitle": MessageLookupByLibrary.simpleMessage("Neuer Titel"),
    "nextcloudAddress": MessageLookupByLibrary.simpleMessage(
      "Nextcloud-Serveradresse",
    ),
    "nextcloudCancelLogin": MessageLookupByLibrary.simpleMessage(
      "Anmeldung abbrechen",
    ),
    "nextcloudChooseFolder": MessageLookupByLibrary.simpleMessage(
      "Ordner auswählen",
    ),
    "nextcloudConnect": MessageLookupByLibrary.simpleMessage("Verbinden"),
    "nextcloudDisconnect": MessageLookupByLibrary.simpleMessage(
      "Verbindung trennen",
    ),
    "nextcloudNotConnected": MessageLookupByLibrary.simpleMessage(
      "Nicht verbunden",
    ),
    "nextcloudParentFolder": MessageLookupByLibrary.simpleMessage(
      "Übergeordneter Ordner",
    ),
    "nextcloudReplace": MessageLookupByLibrary.simpleMessage("Ersetzen"),
    "nextcloudReplaceMessage": MessageLookupByLibrary.simpleMessage(
      "Ein Notizbuch mit diesem Namen existiert bereits. Ersetzen?",
    ),
    "nextcloudReplaceTitle": MessageLookupByLibrary.simpleMessage(
      "Notizbuch ersetzen?",
    ),
    "nextcloudUseFolder": MessageLookupByLibrary.simpleMessage(
      "Diesen Ordner verwenden",
    ),
    "noFileSelected": MessageLookupByLibrary.simpleMessage(
      "Keine Datei gewählt",
    ),
    "noRecentFiles": MessageLookupByLibrary.simpleMessage(
      "Keine zuletzt verwendeten Dateien.",
    ),
    "noSavedNotebooks": MessageLookupByLibrary.simpleMessage(
      "Noch keine gespeicherten Notizbücher.",
    ),
    "notImplemented": MessageLookupByLibrary.simpleMessage(
      " (nicht implementiert)",
    ),
    "notWorkingYet": MessageLookupByLibrary.simpleMessage(
      "Funktioniert noch nicht.",
    ),
    "notebookActionUnavailable": MessageLookupByLibrary.simpleMessage(
      "Der Speicheranbieter ist nicht verfügbar oder unterstützt diese Aktion nicht.",
    ),
    "notebookEditConflict": MessageLookupByLibrary.simpleMessage(
      "Das Notizbuch wurde im Speicher geändert. Speichern Sie eine separate Kopie, um beide Versionen zu bewahren.",
    ),
    "notebookMoved": MessageLookupByLibrary.simpleMessage(
      "Notizbuch verschoben.",
    ),
    "okay": MessageLookupByLibrary.simpleMessage("Okay"),
    "open": MessageLookupByLibrary.simpleMessage("Öffnen"),
    "openNavigation": MessageLookupByLibrary.simpleMessage("Navigation öffnen"),
    "opening": MessageLookupByLibrary.simpleMessage("Öffne"),
    "openingFile": MessageLookupByLibrary.simpleMessage("Öffne Datei"),
    "pageBackground": MessageLookupByLibrary.simpleMessage("Hintergrund"),
    "pdf": MessageLookupByLibrary.simpleMessage("PDF"),
    "pen": MessageLookupByLibrary.simpleMessage("Stift"),
    "quota": MessageLookupByLibrary.simpleMessage("Speicher"),
    "recentAllProviders": MessageLookupByLibrary.simpleMessage("Alle Speicher"),
    "recentBackendUnavailable": MessageLookupByLibrary.simpleMessage(
      "Der Speicher ist nicht verfügbar. Verbinden Sie das ursprüngliche Konto und den Ordner erneut.",
    ),
    "recentClearFilters": MessageLookupByLibrary.simpleMessage(
      "Filter zurücksetzen",
    ),
    "recentClearSearch": MessageLookupByLibrary.simpleMessage("Suche löschen"),
    "recentFiles": MessageLookupByLibrary.simpleMessage(
      "Zuletzt verwendete Dokumente",
    ),
    "recentNoMatches": MessageLookupByLibrary.simpleMessage(
      "Keine zuletzt geöffneten Dokumente entsprechen diesen Filtern.",
    ),
    "recentProviderFilter": MessageLookupByLibrary.simpleMessage(
      "Speicheranbieter",
    ),
    "recentProviderUnavailable": MessageLookupByLibrary.simpleMessage(
      "Nicht verfügbar",
    ),
    "recentSearch": MessageLookupByLibrary.simpleMessage(
      "Titel, Pfad oder PDF-Hintergrund suchen",
    ),
    "recentSortAZ": MessageLookupByLibrary.simpleMessage("Titel: A–Z"),
    "recentSortLabel": MessageLookupByLibrary.simpleMessage("Sortieren nach"),
    "recentSortNewest": MessageLookupByLibrary.simpleMessage(
      "Änderung: neueste zuerst",
    ),
    "recentSortOldest": MessageLookupByLibrary.simpleMessage(
      "Änderung: älteste zuerst",
    ),
    "recentSortOpened": MessageLookupByLibrary.simpleMessage(
      "Zuletzt geöffnet",
    ),
    "recentSortZA": MessageLookupByLibrary.simpleMessage("Titel: Z–A"),
    "recoveryDiscard": MessageLookupByLibrary.simpleMessage(
      "Entwurf verwerfen",
    ),
    "recoveryLater": MessageLookupByLibrary.simpleMessage("Später"),
    "recoveryLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Wiederherstellungsentwürfe konnten nicht überprüft werden.",
    ),
    "recoveryMessage": m0,
    "recoveryOpen": MessageLookupByLibrary.simpleMessage("Wiederherstellen"),
    "recoverySaveFailed": MessageLookupByLibrary.simpleMessage(
      "Der Wiederherstellungsentwurf konnte nicht gespeichert werden. Bitte speichern Sie Ihre Arbeit manuell.",
    ),
    "recoveryTitle": MessageLookupByLibrary.simpleMessage(
      "Ungespeicherte Arbeit wiederherstellen?",
    ),
    "removeSavedNotebook": MessageLookupByLibrary.simpleMessage(
      "Aus gespeicherten Notizbüchern entfernen",
    ),
    "renameFolderAccess": MessageLookupByLibrary.simpleMessage(
      "Wählen Sie zum Umbenennen den aktuellen Ordner des Notizbuchs. Ein anderer Ordner bricht den Vorgang ab.",
    ),
    "renameNotebook": MessageLookupByLibrary.simpleMessage("Umbenennen"),
    "retrySourceDelete": MessageLookupByLibrary.simpleMessage(
      "Löschen wiederholen",
    ),
    "ruled": MessageLookupByLibrary.simpleMessage("Liniert mit Rand"),
    "safEditedCopy": MessageLookupByLibrary.simpleMessage(
      " (ausstehender Speichervorgang)",
    ),
    "safOriginalCopy": MessageLookupByLibrary.simpleMessage(
      " (vor dem unterbrochenen Speichern)",
    ),
    "safSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Der Dokumentanbieter hat das Speichern nicht bestätigt. Wiederherstellungskopien sind auf diesem Gerät gespeichert. Öffnen Sie die App erneut, um sie wiederherzustellen, und verwenden Sie dann „Speichern unter“.",
    ),
    "save": MessageLookupByLibrary.simpleMessage("Speichern"),
    "saveAs": MessageLookupByLibrary.simpleMessage("Speichern unter..."),
    "savedNotebooks": MessageLookupByLibrary.simpleMessage(
      "Gespeicherte Notizbücher",
    ),
    "savingFile": MessageLookupByLibrary.simpleMessage("Speichere Datei..."),
    "selectColor": MessageLookupByLibrary.simpleMessage("Farbe wählen"),
    "selectNotImplemented": MessageLookupByLibrary.simpleMessage(
      "Auswählen (nicht implementiert)",
    ),
    "setDocumentTitle": MessageLookupByLibrary.simpleMessage(
      "Titel des Dokuments ändern",
    ),
    "settingsAppearanceSection": MessageLookupByLibrary.simpleMessage(
      "Erscheinungsbild",
    ),
    "settingsCacheSection": MessageLookupByLibrary.simpleMessage("Cache"),
    "settingsCloudSection": MessageLookupByLibrary.simpleMessage(
      "Cloud-Anbieter",
    ),
    "settingsDrawingSection": MessageLookupByLibrary.simpleMessage("Zeichnen"),
    "settingsTheme": MessageLookupByLibrary.simpleMessage("Design"),
    "settingsThemeDark": MessageLookupByLibrary.simpleMessage("Dunkel"),
    "settingsThemeLight": MessageLookupByLibrary.simpleMessage("Hell"),
    "settingsThemeSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Das Design wurde angewendet, konnte aber nicht gespeichert werden.",
    ),
    "settingsThemeSystem": MessageLookupByLibrary.simpleMessage("System"),
    "settingsTitle": MessageLookupByLibrary.simpleMessage("Einstellungen"),
    "shapeCircle": MessageLookupByLibrary.simpleMessage("Kreis"),
    "shapeEllipse": MessageLookupByLibrary.simpleMessage("Ellipse"),
    "shapeLine": MessageLookupByLibrary.simpleMessage("Linie"),
    "shapeOutlineColor": MessageLookupByLibrary.simpleMessage("Umrissfarbe"),
    "shapeRectangle": MessageLookupByLibrary.simpleMessage("Rechteck"),
    "shapeSquare": MessageLookupByLibrary.simpleMessage("Quadrat"),
    "shapes": MessageLookupByLibrary.simpleMessage("Formen"),
    "sharePage": MessageLookupByLibrary.simpleMessage("Seite teilen..."),
    "sidebarLibrary": MessageLookupByLibrary.simpleMessage("Bibliothek"),
    "sidebarLocalDevice": MessageLookupByLibrary.simpleMessage("Lokales Gerät"),
    "sidebarRecent": MessageLookupByLibrary.simpleMessage("Zuletzt geöffnet"),
    "sidebarStorage": MessageLookupByLibrary.simpleMessage("Speicher"),
    "simplifyStrokes": MessageLookupByLibrary.simpleMessage(
      "Stiftstriche vereinfachen",
    ),
    "simplifyStrokesDescription": MessageLookupByLibrary.simpleMessage(
      "Punkte in neuen Stiftstrichen reduzieren, um Speicherplatz zu sparen.",
    ),
    "sourceCode": MessageLookupByLibrary.simpleMessage("Quellcode"),
    "stillSaving": MessageLookupByLibrary.simpleMessage(
      "Speichern läuft noch. Lassen Sie das Notizbuch geöffnet, bis der Vorgang abgeschlossen ist.",
    ),
    "storageBackend": MessageLookupByLibrary.simpleMessage("Speicherort"),
    "storageFolderOnboarding": MessageLookupByLibrary.simpleMessage(
      "Nach dem Verbinden wählen Sie einen Ordner aus. Dokumente müssen sich in diesem Ordner oder seinen Unterordnern befinden.",
    ),
    "strokeWidth": MessageLookupByLibrary.simpleMessage("Stiftstärke:"),
    "stylusPressureSensitivity": MessageLookupByLibrary.simpleMessage(
      "Druckempfindlichkeit des Eingabestifts",
    ),
    "stylusPressureSensitivityDescription":
        MessageLookupByLibrary.simpleMessage(
          "Die Breite neuer Stiftstriche anhand des Stiftdrucks anpassen, sofern verfügbar.",
        ),
    "successfullySaved": MessageLookupByLibrary.simpleMessage(
      "Erfolgreich gespeichert.",
    ),
    "successfullyShared": MessageLookupByLibrary.simpleMessage(
      "Erfolgreich geteilt:",
    ),
    "textNotImplemented": MessageLookupByLibrary.simpleMessage(
      "Text (nicht implementiert)",
    ),
    "theFollowingErrorWasDetected": MessageLookupByLibrary.simpleMessage(
      "Folgender Fehler ist aufgetreten:",
    ),
    "thereWereNoMorePagesWeAddedOne": MessageLookupByLibrary.simpleMessage(
      "Es waren keine Seiten mehr übrig. Wir haben eine hinzugefügt.",
    ),
    "thumbnailSaveWarning": MessageLookupByLibrary.simpleMessage(
      "Das Notizbuch wurde gespeichert, aber sein Vorschaubild konnte nicht aktualisiert werden.",
    ),
    "tool": MessageLookupByLibrary.simpleMessage("Werkzeug"),
    "toolboxNotImplementedYet": MessageLookupByLibrary.simpleMessage(
      "Werkzeugkasten noch nicht implementiert.",
    ),
    "tools": MessageLookupByLibrary.simpleMessage("Werkzeuge"),
    "undoLastOperation": MessageLookupByLibrary.simpleMessage(
      "Letzten Vorgang rückgängig machen",
    ),
    "unfortunatelyThereWasAnErrorSavingThisFile":
        MessageLookupByLibrary.simpleMessage(
          "Leider gab es ein Problem beim Speichern dieser Datei.",
        ),
    "used": MessageLookupByLibrary.simpleMessage("verwendet"),
    "whiteoutEraserNotImplemented": MessageLookupByLibrary.simpleMessage(
      "Weißer Radierer (noch nicht implementiert)",
    ),
    "workspaceCreate": MessageLookupByLibrary.simpleMessage(
      "Notizbuch erstellen",
    ),
    "workspaceEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "Erstelle dein erstes Notizbuch oder öffne ein vorhandenes Dokument.",
    ),
    "workspaceEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "Dein Arbeitsbereich ist bereit",
    ),
    "workspaceModified": m1,
    "workspaceOpen": MessageLookupByLibrary.simpleMessage("Dokument öffnen"),
    "workspaceRecents": MessageLookupByLibrary.simpleMessage(
      "Zuletzt verwendete Notizbücher & Dokumente",
    ),
    "workspaceSubtitle": MessageLookupByLibrary.simpleMessage(
      "Deine Notizbücher und Dokumente an einem Ort.",
    ),
    "workspaceTitle": MessageLookupByLibrary.simpleMessage(
      "Dein Arbeitsbereich",
    ),
    "xournalMobileEditionIsAnUnofficialProjectTryingToMake":
        MessageLookupByLibrary.simpleMessage(
          "Xournal++ Mobile ist ein Projekt, das es versucht, Xournal++ Dateien und -Funktionen auf anderen Geräten bereitzustellen.",
        ),
    "youDidNotSelectAnyFile": MessageLookupByLibrary.simpleMessage(
      "Du hast keine Datei ausgewählt..",
    ),
    "youveBeenRedirectedToTheLocalApp": MessageLookupByLibrary.simpleMessage(
      "Du wurdest in die lokale App weitergeleitet.",
    ),
    "zoomControls": MessageLookupByLibrary.simpleMessage("Zoom"),
    "zoomIn": MessageLookupByLibrary.simpleMessage("Vergrößern"),
    "zoomOut": MessageLookupByLibrary.simpleMessage("Verkleinern"),
  };
}
