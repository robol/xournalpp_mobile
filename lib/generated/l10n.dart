// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Save the new background PDF separately (for portability)`
  String get annotationMarginsSaveBackground {
    return Intl.message(
      'Save the new background PDF separately (for portability)',
      name: 'annotationMarginsSaveBackground',
      desc: '',
      args: [],
    );
  }

  /// `Add annotation margins (experimental)`
  String get annotationMarginsTitle {
    return Intl.message(
      'Add annotation margins (experimental)',
      name: 'annotationMarginsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Create a separate notebook with extra writing space on the right of every page. Existing notes stay editable; paper styles extend into the margin.`
  String get annotationMarginsDescription {
    return Intl.message(
      'Create a separate notebook with extra writing space on the right of every page. Existing notes stay editable; paper styles extend into the margin.',
      name: 'annotationMarginsDescription',
      desc: '',
      args: [],
    );
  }

  /// `Percentage of page width`
  String get annotationMarginsPercent {
    return Intl.message(
      'Percentage of page width',
      name: 'annotationMarginsPercent',
      desc: '',
      args: [],
    );
  }

  /// `Millimeters`
  String get annotationMarginsMillimeters {
    return Intl.message(
      'Millimeters',
      name: 'annotationMarginsMillimeters',
      desc: '',
      args: [],
    );
  }

  /// `Right margin width`
  String get annotationMarginsWidth {
    return Intl.message(
      'Right margin width',
      name: 'annotationMarginsWidth',
      desc: '',
      args: [],
    );
  }

  /// `Enter 0–300% or 0–500 mm (greater than zero).`
  String get annotationMarginsInvalidWidth {
    return Intl.message(
      'Enter 0–300% or 0–500 mm (greater than zero).',
      name: 'annotationMarginsInvalidWidth',
      desc: '',
      args: [],
    );
  }

  /// `Create copy`
  String get annotationMarginsCreate {
    return Intl.message(
      'Create copy',
      name: 'annotationMarginsCreate',
      desc: '',
      args: [],
    );
  }

  /// `Could not create annotation margins:`
  String get annotationMarginsFailed {
    return Intl.message(
      'Could not create annotation margins:',
      name: 'annotationMarginsFailed',
      desc: '',
      args: [],
    );
  }

  /// `PDF annotation margins are not yet supported on the web.`
  String get annotationMarginsWebPdfUnsupported {
    return Intl.message(
      'PDF annotation margins are not yet supported on the web.',
      name: 'annotationMarginsWebPdfUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `PDF backgrounds are not copied`
  String get internalPdfExternalTitle {
    return Intl.message(
      'PDF backgrounds are not copied',
      name: 'internalPdfExternalTitle',
      desc: '',
      args: [],
    );
  }

  /// `Local storage saves the notebook file only. PDF backgrounds kept in Internal storage may need to be located again. Keep the Internal notebook or retain the original PDFs separately.`
  String get internalPdfExternalWarning {
    return Intl.message(
      'Local storage saves the notebook file only. PDF backgrounds kept in Internal storage may need to be located again. Keep the Internal notebook or retain the original PDFs separately.',
      name: 'internalPdfExternalWarning',
      desc: '',
      args: [],
    );
  }

  /// `Internal`
  String get internalStorage {
    return Intl.message(
      'Internal',
      name: 'internalStorage',
      desc: '',
      args: [],
    );
  }

  /// `Delete notebook`
  String get internalDelete {
    return Intl.message(
      'Delete notebook',
      name: 'internalDelete',
      desc: '',
      args: [],
    );
  }

  /// `Permanently delete this internal notebook and its stored PDF backgrounds?`
  String get internalDeleteConfirm {
    return Intl.message(
      'Permanently delete this internal notebook and its stored PDF backgrounds?',
      name: 'internalDeleteConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Open cached copy?`
  String get cacheOpenTitle {
    return Intl.message(
      'Open cached copy?',
      name: 'cacheOpenTitle',
      desc: '',
      args: [],
    );
  }

  /// `You are editing a cached copy. It may be outdated. Saving to the original location may overwrite newer changes.`
  String get cacheWarning {
    return Intl.message(
      'You are editing a cached copy. It may be outdated. Saving to the original location may overwrite newer changes.',
      name: 'cacheWarning',
      desc: '',
      args: [],
    );
  }

  /// `Local checkpoint`
  String get cacheCheckpoint {
    return Intl.message(
      'Local checkpoint',
      name: 'cacheCheckpoint',
      desc: '',
      args: [],
    );
  }

  /// `Includes unsaved edits`
  String get cacheUnsaved {
    return Intl.message(
      'Includes unsaved edits',
      name: 'cacheUnsaved',
      desc: '',
      args: [],
    );
  }

  /// `Last confirmed version`
  String get cacheSaved {
    return Intl.message(
      'Last confirmed version',
      name: 'cacheSaved',
      desc: '',
      args: [],
    );
  }

  /// `Some PDF backgrounds are missing.`
  String get cacheIncomplete {
    return Intl.message(
      'Some PDF backgrounds are missing.',
      name: 'cacheIncomplete',
      desc: '',
      args: [],
    );
  }

  /// `Open cached copy`
  String get cacheOpen {
    return Intl.message(
      'Open cached copy',
      name: 'cacheOpen',
      desc: '',
      args: [],
    );
  }

  /// `Overwrite original?`
  String get cacheOverwriteTitle {
    return Intl.message(
      'Overwrite original?',
      name: 'cacheOverwriteTitle',
      desc: '',
      args: [],
    );
  }

  /// `Save a copy`
  String get cacheSaveCopy {
    return Intl.message(
      'Save a copy',
      name: 'cacheSaveCopy',
      desc: '',
      args: [],
    );
  }

  /// `Overwrite original`
  String get cacheOverwrite {
    return Intl.message(
      'Overwrite original',
      name: 'cacheOverwrite',
      desc: '',
      args: [],
    );
  }

  /// `The local cache is unavailable.`
  String get cacheUnavailable {
    return Intl.message(
      'The local cache is unavailable.',
      name: 'cacheUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `No cached notebooks are available.`
  String get cacheEmpty {
    return Intl.message(
      'No cached notebooks are available.',
      name: 'cacheEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Local notebook cache`
  String get cacheSetting {
    return Intl.message(
      'Local notebook cache',
      name: 'cacheSetting',
      desc: '',
      args: [],
    );
  }

  /// `Keep local copies of notebooks and PDF backgrounds for provider failures. Storage usage can grow. Turning this off retains existing copies until cleared.`
  String get cacheSettingDescription {
    return Intl.message(
      'Keep local copies of notebooks and PDF backgrounds for provider failures. Storage usage can grow. Turning this off retains existing copies until cleared.',
      name: 'cacheSettingDescription',
      desc: '',
      args: [],
    );
  }

  /// `Clear cache`
  String get cacheClear {
    return Intl.message('Clear cache', name: 'cacheClear', desc: '', args: []);
  }

  /// `Delete all cached notebooks and PDFs? Recovery drafts will be kept.`
  String get cacheClearConfirm {
    return Intl.message(
      'Delete all cached notebooks and PDFs? Recovery drafts will be kept.',
      name: 'cacheClearConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Cached notebooks`
  String get cacheBrowse {
    return Intl.message(
      'Cached notebooks',
      name: 'cacheBrowse',
      desc: '',
      args: [],
    );
  }

  /// `The local copy could not be updated. The provider operation was not affected.`
  String get cacheUpdateFailed {
    return Intl.message(
      'The local copy could not be updated. The provider operation was not affected.',
      name: 'cacheUpdateFailed',
      desc: '',
      args: [],
    );
  }

  /// `After connecting, you will choose a folder. Documents must be in that folder or its subfolders.`
  String get storageFolderOnboarding {
    return Intl.message(
      'After connecting, you will choose a folder. Documents must be in that folder or its subfolders.',
      name: 'storageFolderOnboarding',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get googleDriveConnected {
    return Intl.message(
      'Connected',
      name: 'googleDriveConnected',
      desc: '',
      args: [],
    );
  }

  /// `Connect Google Drive`
  String get googleDriveConnect {
    return Intl.message(
      'Connect Google Drive',
      name: 'googleDriveConnect',
      desc: '',
      args: [],
    );
  }

  /// `Storage is unavailable. Reconnect the original account and folder.`
  String get recentBackendUnavailable {
    return Intl.message(
      'Storage is unavailable. Reconnect the original account and folder.',
      name: 'recentBackendUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Not connected`
  String get nextcloudNotConnected {
    return Intl.message(
      'Not connected',
      name: 'nextcloudNotConnected',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect`
  String get nextcloudDisconnect {
    return Intl.message(
      'Disconnect',
      name: 'nextcloudDisconnect',
      desc: '',
      args: [],
    );
  }

  /// `Nextcloud server address`
  String get nextcloudAddress {
    return Intl.message(
      'Nextcloud server address',
      name: 'nextcloudAddress',
      desc: '',
      args: [],
    );
  }

  /// `Connect`
  String get nextcloudConnect {
    return Intl.message(
      'Connect',
      name: 'nextcloudConnect',
      desc: '',
      args: [],
    );
  }

  /// `Cancel login`
  String get nextcloudCancelLogin {
    return Intl.message(
      'Cancel login',
      name: 'nextcloudCancelLogin',
      desc: '',
      args: [],
    );
  }

  /// `Choose a folder`
  String get nextcloudChooseFolder {
    return Intl.message(
      'Choose a folder',
      name: 'nextcloudChooseFolder',
      desc: '',
      args: [],
    );
  }

  /// `Parent folder`
  String get nextcloudParentFolder {
    return Intl.message(
      'Parent folder',
      name: 'nextcloudParentFolder',
      desc: '',
      args: [],
    );
  }

  /// `Use this folder`
  String get nextcloudUseFolder {
    return Intl.message(
      'Use this folder',
      name: 'nextcloudUseFolder',
      desc: '',
      args: [],
    );
  }

  /// `Replace notebook?`
  String get nextcloudReplaceTitle {
    return Intl.message(
      'Replace notebook?',
      name: 'nextcloudReplaceTitle',
      desc: '',
      args: [],
    );
  }

  /// `A notebook with this name already exists. Replace it?`
  String get nextcloudReplaceMessage {
    return Intl.message(
      'A notebook with this name already exists. Replace it?',
      name: 'nextcloudReplaceMessage',
      desc: '',
      args: [],
    );
  }

  /// `Replace`
  String get nextcloudReplace {
    return Intl.message(
      'Replace',
      name: 'nextcloudReplace',
      desc: '',
      args: [],
    );
  }

  /// `Storage location`
  String get storageBackend {
    return Intl.message(
      'Storage location',
      name: 'storageBackend',
      desc: '',
      args: [],
    );
  }

  /// `Local storage`
  String get localStorage {
    return Intl.message(
      'Local storage',
      name: 'localStorage',
      desc: '',
      args: [],
    );
  }

  /// `Saved notebooks`
  String get savedNotebooks {
    return Intl.message(
      'Saved notebooks',
      name: 'savedNotebooks',
      desc: '',
      args: [],
    );
  }

  /// `No saved notebooks yet.`
  String get noSavedNotebooks {
    return Intl.message(
      'No saved notebooks yet.',
      name: 'noSavedNotebooks',
      desc: '',
      args: [],
    );
  }

  /// `Remove from saved notebooks`
  String get removeSavedNotebook {
    return Intl.message(
      'Remove from saved notebooks',
      name: 'removeSavedNotebook',
      desc: '',
      args: [],
    );
  }

  /// `Could not check for recovery drafts.`
  String get recoveryLoadFailed {
    return Intl.message(
      'Could not check for recovery drafts.',
      name: 'recoveryLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not save a recovery draft. Save your work manually.`
  String get recoverySaveFailed {
    return Intl.message(
      'Could not save a recovery draft. Save your work manually.',
      name: 'recoverySaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Recover unsaved work?`
  String get recoveryTitle {
    return Intl.message(
      'Recover unsaved work?',
      name: 'recoveryTitle',
      desc: '',
      args: [],
    );
  }

  /// `An unsaved draft of {name} was found. Recover it?`
  String recoveryMessage(String name) {
    return Intl.message(
      'An unsaved draft of $name was found. Recover it?',
      name: 'recoveryMessage',
      desc: '',
      args: [name],
    );
  }

  /// `Later`
  String get recoveryLater {
    return Intl.message('Later', name: 'recoveryLater', desc: '', args: []);
  }

  /// `Discard draft`
  String get recoveryDiscard {
    return Intl.message(
      'Discard draft',
      name: 'recoveryDiscard',
      desc: '',
      args: [],
    );
  }

  /// `Recover`
  String get recoveryOpen {
    return Intl.message('Recover', name: 'recoveryOpen', desc: '', args: []);
  }

  /// `Shapes`
  String get shapes {
    return Intl.message('Shapes', name: 'shapes', desc: '', args: []);
  }

  /// `Line`
  String get shapeLine {
    return Intl.message('Line', name: 'shapeLine', desc: '', args: []);
  }

  /// `Circle`
  String get shapeCircle {
    return Intl.message('Circle', name: 'shapeCircle', desc: '', args: []);
  }

  /// `Square`
  String get shapeSquare {
    return Intl.message('Square', name: 'shapeSquare', desc: '', args: []);
  }

  /// `Ellipse`
  String get shapeEllipse {
    return Intl.message('Ellipse', name: 'shapeEllipse', desc: '', args: []);
  }

  /// `Rectangle`
  String get shapeRectangle {
    return Intl.message(
      'Rectangle',
      name: 'shapeRectangle',
      desc: '',
      args: [],
    );
  }

  /// `Outline color`
  String get shapeOutlineColor {
    return Intl.message(
      'Outline color',
      name: 'shapeOutlineColor',
      desc: '',
      args: [],
    );
  }

  /// `Simplify strokes`
  String get simplifyStrokes {
    return Intl.message(
      'Simplify strokes',
      name: 'simplifyStrokes',
      desc: '',
      args: [],
    );
  }

  /// `Reduce points in newly drawn strokes to save space.`
  String get simplifyStrokesDescription {
    return Intl.message(
      'Reduce points in newly drawn strokes to save space.',
      name: 'simplifyStrokesDescription',
      desc: '',
      args: [],
    );
  }

  /// `Stylus pressure sensitivity`
  String get stylusPressureSensitivity {
    return Intl.message(
      'Stylus pressure sensitivity',
      name: 'stylusPressureSensitivity',
      desc: '',
      args: [],
    );
  }

  /// `Adjust new pen stroke widths using stylus pressure when available.`
  String get stylusPressureSensitivityDescription {
    return Intl.message(
      'Adjust new pen stroke widths using stylus pressure when available.',
      name: 'stylusPressureSensitivityDescription',
      desc: '',
      args: [],
    );
  }

  /// `New Document`
  String get newDocument {
    return Intl.message(
      'New Document',
      name: 'newDocument',
      desc: '',
      args: [],
    );
  }

  /// `Tools`
  String get tools {
    return Intl.message('Tools', name: 'tools', desc: '', args: []);
  }

  /// `Toolbox not implemented yet.`
  String get toolboxNotImplementedYet {
    return Intl.message(
      'Toolbox not implemented yet.',
      name: 'toolboxNotImplementedYet',
      desc: '',
      args: [],
    );
  }

  /// `Set document title`
  String get setDocumentTitle {
    return Intl.message(
      'Set document title',
      name: 'setDocumentTitle',
      desc: '',
      args: [],
    );
  }

  /// `New title`
  String get newTitle {
    return Intl.message('New title', name: 'newTitle', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Apply`
  String get apply {
    return Intl.message('Apply', name: 'apply', desc: '', args: []);
  }

  /// `official mobile app`
  String get mobileEditionUnofficial {
    return Intl.message(
      'official mobile app',
      name: 'mobileEditionUnofficial',
      desc: '',
      args: [],
    );
  }

  /// `Open`
  String get open {
    return Intl.message('Open', name: 'open', desc: '', args: []);
  }

  /// `New`
  String get newFile {
    return Intl.message('New', name: 'newFile', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// ` (not implemented)`
  String get notImplemented {
    return Intl.message(
      ' (not implemented)',
      name: 'notImplemented',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
  }

  /// `About Xournal++ Mobile`
  String get aboutXournalMobileEdition {
    return Intl.message(
      'About Xournal++ Mobile',
      name: 'aboutXournalMobileEdition',
      desc: '',
      args: [],
    );
  }

  /// `Xournal++ Mobile is a project trying to make Xournal++ files and features available on different devices.`
  String get xournalMobileEditionIsAnUnofficialProjectTryingToMake {
    return Intl.message(
      'Xournal++ Mobile is a project trying to make Xournal++ files and features available on different devices.',
      name: 'xournalMobileEditionIsAnUnofficialProjectTryingToMake',
      desc: '',
      args: [],
    );
  }

  /// `About Xournal++`
  String get aboutXournal {
    return Intl.message(
      'About Xournal++',
      name: 'aboutXournal',
      desc: '',
      args: [],
    );
  }

  /// `Source Code`
  String get sourceCode {
    return Intl.message('Source Code', name: 'sourceCode', desc: '', args: []);
  }

  /// `Okay`
  String get okay {
    return Intl.message('Okay', name: 'okay', desc: '', args: []);
  }

  /// `Double tap to change.`
  String get doubleTapToChange {
    return Intl.message(
      'Double tap to change.',
      name: 'doubleTapToChange',
      desc: '',
      args: [],
    );
  }

  /// `Not working yet.`
  String get notWorkingYet {
    return Intl.message(
      'Not working yet.',
      name: 'notWorkingYet',
      desc: '',
      args: [],
    );
  }

  /// `Loading file...`
  String get loadingFile {
    return Intl.message(
      'Loading file...',
      name: 'loadingFile',
      desc: '',
      args: [],
    );
  }

  /// `No file selected`
  String get noFileSelected {
    return Intl.message(
      'No file selected',
      name: 'noFileSelected',
      desc: '',
      args: [],
    );
  }

  /// `You did not select any file.`
  String get youDidNotSelectAnyFile {
    return Intl.message(
      'You did not select any file.',
      name: 'youDidNotSelectAnyFile',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Recent files`
  String get recentFiles {
    return Intl.message(
      'Recent files',
      name: 'recentFiles',
      desc: '',
      args: [],
    );
  }

  /// `New notebook`
  String get newNotebook {
    return Intl.message(
      'New notebook',
      name: 'newNotebook',
      desc: '',
      args: [],
    );
  }

  /// `No recent files.`
  String get noRecentFiles {
    return Intl.message(
      'No recent files.',
      name: 'noRecentFiles',
      desc: '',
      args: [],
    );
  }

  /// `Opening file`
  String get openingFile {
    return Intl.message(
      'Opening file',
      name: 'openingFile',
      desc: '',
      args: [],
    );
  }

  /// `Error opening file`
  String get errorOpeningFile {
    return Intl.message(
      'Error opening file',
      name: 'errorOpeningFile',
      desc: '',
      args: [],
    );
  }

  /// `Drop files to open`
  String get dropFilesToOpen {
    return Intl.message(
      'Drop files to open',
      name: 'dropFilesToOpen',
      desc: '',
      args: [],
    );
  }

  /// `Error loading file`
  String get errorLoadingFile {
    return Intl.message(
      'Error loading file',
      name: 'errorLoadingFile',
      desc: '',
      args: [],
    );
  }

  /// `The following error was detected:`
  String get theFollowingErrorWasDetected {
    return Intl.message(
      'The following error was detected:',
      name: 'theFollowingErrorWasDetected',
      desc: '',
      args: [],
    );
  }

  /// `Copy error message`
  String get copyErrorMessage {
    return Intl.message(
      'Copy error message',
      name: 'copyErrorMessage',
      desc: '',
      args: [],
    );
  }

  /// `I'm very sorry, but I couldn't read the file `
  String get imVerySorryButICouldntReadTheFile {
    return Intl.message(
      'I\'m very sorry, but I couldn\'t read the file ',
      name: 'imVerySorryButICouldntReadTheFile',
      desc: '',
      args: [],
    );
  }

  /// `. Are you sure I have the permission? And are you sure it is a Xournal++ file?`
  String get areYouSureIHaveThePermissionAndAreYou {
    return Intl.message(
      '. Are you sure I have the permission? And are you sure it is a Xournal++ file?',
      name: 'areYouSureIHaveThePermissionAndAreYou',
      desc: '',
      args: [],
    );
  }

  /// `Error`
  String get error {
    return Intl.message('Error', name: 'error', desc: '', args: []);
  }

  /// `You've been redirected to the local app.`
  String get youveBeenRedirectedToTheLocalApp {
    return Intl.message(
      'You\'ve been redirected to the local app.',
      name: 'youveBeenRedirectedToTheLocalApp',
      desc: '',
      args: [],
    );
  }

  /// `Opening`
  String get opening {
    return Intl.message('Opening', name: 'opening', desc: '', args: []);
  }

  /// `Background`
  String get background {
    return Intl.message('Background', name: 'background', desc: '', args: []);
  }

  /// `Abort`
  String get abort {
    return Intl.message('Abort', name: 'abort', desc: '', args: []);
  }

  /// `Home`
  String get home {
    return Intl.message('Home', name: 'home', desc: '', args: []);
  }

  /// `Tool`
  String get tool {
    return Intl.message('Tool', name: 'tool', desc: '', args: []);
  }

  /// `Pen`
  String get pen {
    return Intl.message('Pen', name: 'pen', desc: '', args: []);
  }

  /// `Highlighter`
  String get highlighter {
    return Intl.message('Highlighter', name: 'highlighter', desc: '', args: []);
  }

  /// `Move`
  String get move {
    return Intl.message('Move', name: 'move', desc: '', args: []);
  }

  /// `Text (not implemented)`
  String get textNotImplemented {
    return Intl.message(
      'Text (not implemented)',
      name: 'textNotImplemented',
      desc: '',
      args: [],
    );
  }

  /// `LaTeX (not implemented)`
  String get latexNotImplemented {
    return Intl.message(
      'LaTeX (not implemented)',
      name: 'latexNotImplemented',
      desc: '',
      args: [],
    );
  }

  /// `Eraser`
  String get eraser {
    return Intl.message('Eraser', name: 'eraser', desc: '', args: []);
  }

  /// `Select (not implemented)`
  String get selectNotImplemented {
    return Intl.message(
      'Select (not implemented)',
      name: 'selectNotImplemented',
      desc: '',
      args: [],
    );
  }

  /// `Stroke width:`
  String get strokeWidth {
    return Intl.message(
      'Stroke width:',
      name: 'strokeWidth',
      desc: '',
      args: [],
    );
  }

  /// `Select color`
  String get selectColor {
    return Intl.message(
      'Select color',
      name: 'selectColor',
      desc: '',
      args: [],
    );
  }

  /// `Color`
  String get color {
    return Intl.message('Color', name: 'color', desc: '', args: []);
  }

  /// `Add page`
  String get addPage {
    return Intl.message('Add page', name: 'addPage', desc: '', args: []);
  }

  /// `There were no more pages. We added one.`
  String get thereWereNoMorePagesWeAddedOne {
    return Intl.message(
      'There were no more pages. We added one.',
      name: 'thereWereNoMorePagesWeAddedOne',
      desc: '',
      args: [],
    );
  }

  /// `PDF`
  String get pdf {
    return Intl.message('PDF', name: 'pdf', desc: '', args: []);
  }

  /// `Image`
  String get image {
    return Intl.message('Image', name: 'image', desc: '', args: []);
  }

  /// `Dotted`
  String get dotted {
    return Intl.message('Dotted', name: 'dotted', desc: '', args: []);
  }

  /// `Ruled`
  String get ruled {
    return Intl.message('Ruled', name: 'ruled', desc: '', args: []);
  }

  /// `Graph`
  String get graph {
    return Intl.message('Graph', name: 'graph', desc: '', args: []);
  }

  /// `Page background`
  String get pageBackground {
    return Intl.message(
      'Page background',
      name: 'pageBackground',
      desc: '',
      args: [],
    );
  }

  /// `Lined`
  String get lined {
    return Intl.message('Lined', name: 'lined', desc: '', args: []);
  }

  /// `Delete page`
  String get deletePage {
    return Intl.message('Delete page', name: 'deletePage', desc: '', args: []);
  }

  /// `Move page`
  String get movePage {
    return Intl.message('Move page', name: 'movePage', desc: '', args: []);
  }

  /// `New page index`
  String get newPageIndex {
    return Intl.message(
      'New page index',
      name: 'newPageIndex',
      desc: '',
      args: [],
    );
  }

  /// `Between 1 and`
  String get between1And {
    return Intl.message(
      'Between 1 and',
      name: 'between1And',
      desc: '',
      args: [],
    );
  }

  /// `Saving file...`
  String get savingFile {
    return Intl.message(
      'Saving file...',
      name: 'savingFile',
      desc: '',
      args: [],
    );
  }

  /// `Unfortunately, there was an error saving this file.`
  String get unfortunatelyThereWasAnErrorSavingThisFile {
    return Intl.message(
      'Unfortunately, there was an error saving this file.',
      name: 'unfortunatelyThereWasAnErrorSavingThisFile',
      desc: '',
      args: [],
    );
  }

  /// `Successfully saved.`
  String get successfullySaved {
    return Intl.message(
      'Successfully saved.',
      name: 'successfullySaved',
      desc: '',
      args: [],
    );
  }

  /// `Save as...`
  String get saveAs {
    return Intl.message('Save as...', name: 'saveAs', desc: '', args: []);
  }

  /// `Also delete the file from the device (cannot be undone)`
  String get alsoDeleteFile {
    return Intl.message(
      'Also delete the file from the device (cannot be undone)',
      name: 'alsoDeleteFile',
      desc: '',
      args: [],
    );
  }

  /// `Forget`
  String get forgetRecent {
    return Intl.message('Forget', name: 'forgetRecent', desc: '', args: []);
  }

  /// `Forget recent document`
  String get confirmDelete {
    return Intl.message(
      'Forget recent document',
      name: 'confirmDelete',
      desc: '',
      args: [],
    );
  }

  /// `Remove this document from the recent list? The file will remain on your device unless you choose to delete it.`
  String get areYouSureToDeleteTheSelectedFileThisCannot {
    return Intl.message(
      'Remove this document from the recent list? The file will remain on your device unless you choose to delete it.',
      name: 'areYouSureToDeleteTheSelectedFileThisCannot',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `Storage`
  String get quota {
    return Intl.message('Storage', name: 'quota', desc: '', args: []);
  }

  /// `used`
  String get used {
    return Intl.message('used', name: 'used', desc: '', args: []);
  }

  /// `MB`
  String get mb {
    return Intl.message('MB', name: 'mb', desc: '', args: []);
  }

  /// `Share page...`
  String get sharePage {
    return Intl.message('Share page...', name: 'sharePage', desc: '', args: []);
  }

  /// `Successfully shared`
  String get successfullyShared {
    return Intl.message(
      'Successfully shared',
      name: 'successfullyShared',
      desc: '',
      args: [],
    );
  }

  /// `Open navigation`
  String get openNavigation {
    return Intl.message(
      'Open navigation',
      name: 'openNavigation',
      desc: '',
      args: [],
    );
  }

  /// `Could not find the background PDF. Select a new one`
  String get couldNotFindBackgroundPdfSelectNewOne {
    return Intl.message(
      'Could not find the background PDF. Select a new one',
      name: 'couldNotFindBackgroundPdfSelectNewOne',
      desc: '',
      args: [],
    );
  }

  /// `Import PDF`
  String get importPdf {
    return Intl.message('Import PDF', name: 'importPdf', desc: '', args: []);
  }

  /// `This code has been forked by xournalpp_mobile from @TheOneWithTheBraid`
  String get forkedBy {
    return Intl.message(
      'This code has been forked by xournalpp_mobile from @TheOneWithTheBraid',
      name: 'forkedBy',
      desc: '',
      args: [],
    );
  }

  /// `Whiteout eraser (not implemented)`
  String get whiteoutEraserNotImplemented {
    return Intl.message(
      'Whiteout eraser (not implemented)',
      name: 'whiteoutEraserNotImplemented',
      desc: '',
      args: [],
    );
  }

  /// `Your Workspace`
  String get workspaceTitle {
    return Intl.message(
      'Your Workspace',
      name: 'workspaceTitle',
      desc: '',
      args: [],
    );
  }

  /// `A Xournal++ compatible editor.`
  String get workspaceSubtitle {
    return Intl.message(
      'A Xournal++ compatible editor.',
      name: 'workspaceSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Recent Notebooks & Documents`
  String get workspaceRecents {
    return Intl.message(
      'Recent Notebooks & Documents',
      name: 'workspaceRecents',
      desc: '',
      args: [],
    );
  }

  /// `Open Document`
  String get workspaceOpen {
    return Intl.message(
      'Open Document',
      name: 'workspaceOpen',
      desc: '',
      args: [],
    );
  }

  /// `Your workspace is ready`
  String get workspaceEmptyTitle {
    return Intl.message(
      'Your workspace is ready',
      name: 'workspaceEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Create your first notebook or open an existing document to get started.`
  String get workspaceEmptyDescription {
    return Intl.message(
      'Create your first notebook or open an existing document to get started.',
      name: 'workspaceEmptyDescription',
      desc: '',
      args: [],
    );
  }

  /// `Create Notebook`
  String get workspaceCreate {
    return Intl.message(
      'Create Notebook',
      name: 'workspaceCreate',
      desc: '',
      args: [],
    );
  }

  /// `Last modified: {date}`
  String workspaceModified(String date) {
    return Intl.message(
      'Last modified: $date',
      name: 'workspaceModified',
      desc: '',
      args: [date],
    );
  }

  /// `Move to…`
  String get moveTo {
    return Intl.message('Move to…', name: 'moveTo', desc: '', args: []);
  }

  /// `Rename`
  String get renameNotebook {
    return Intl.message('Rename', name: 'renameNotebook', desc: '', args: []);
  }

  /// `Delete this notebook from its storage? This cannot be undone here. Recovery drafts will be kept. Google Drive notebooks will be moved to Trash.`
  String get deleteNotebookConfirm {
    return Intl.message(
      'Delete this notebook from its storage? This cannot be undone here. Recovery drafts will be kept. Google Drive notebooks will be moved to Trash.',
      name: 'deleteNotebookConfirm',
      desc: '',
      args: [],
    );
  }

  /// `This notebook uses stored PDF backgrounds. Moving it to Local storage would leave those backgrounds dependent on the original storage. Use Save As instead.`
  String get movePdfUnsafe {
    return Intl.message(
      'This notebook uses stored PDF backgrounds. Moving it to Local storage would leave those backgrounds dependent on the original storage. Use Save As instead.',
      name: 'movePdfUnsafe',
      desc: '',
      args: [],
    );
  }

  /// `Select the notebook’s current folder to allow renaming. Choosing a different folder will cancel the operation.`
  String get renameFolderAccess {
    return Intl.message(
      'Select the notebook’s current folder to allow renaming. Choosing a different folder will cancel the operation.',
      name: 'renameFolderAccess',
      desc: '',
      args: [],
    );
  }

  /// `Copy saved, but the original could not be deleted. Both copies were kept. Saving now updates the destination.`
  String get moveCopyRetained {
    return Intl.message(
      'Copy saved, but the original could not be deleted. Both copies were kept. Saving now updates the destination.',
      name: 'moveCopyRetained',
      desc: '',
      args: [],
    );
  }

  /// `Notebook moved.`
  String get notebookMoved {
    return Intl.message(
      'Notebook moved.',
      name: 'notebookMoved',
      desc: '',
      args: [],
    );
  }

  /// `Could not move notebook. The original was kept. Choose another name if the destination already exists.`
  String get moveFailed {
    return Intl.message(
      'Could not move notebook. The original was kept. Choose another name if the destination already exists.',
      name: 'moveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Retry deletion`
  String get retrySourceDelete {
    return Intl.message(
      'Retry deletion',
      name: 'retrySourceDelete',
      desc: '',
      args: [],
    );
  }

  /// `The storage provider is unavailable or does not support this action.`
  String get notebookActionUnavailable {
    return Intl.message(
      'The storage provider is unavailable or does not support this action.',
      name: 'notebookActionUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Reopen the original from its storage before moving or renaming a cached notebook.`
  String get moveNeedsFreshSource {
    return Intl.message(
      'Reopen the original from its storage before moving or renaming a cached notebook.',
      name: 'moveNeedsFreshSource',
      desc: '',
      args: [],
    );
  }

  /// `Enter a notebook name without slashes or control characters.`
  String get invalidNotebookName {
    return Intl.message(
      'Enter a notebook name without slashes or control characters.',
      name: 'invalidNotebookName',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settingsTitle {
    return Intl.message('Settings', name: 'settingsTitle', desc: '', args: []);
  }

  /// `Draw with stylus only`
  String get drawStylusOnly {
    return Intl.message(
      'Draw with stylus only',
      name: 'drawStylusOnly',
      desc: '',
      args: [],
    );
  }

  /// `Finger touches pan the page instead of drawing.`
  String get fingerPanHint {
    return Intl.message(
      'Finger touches pan the page instead of drawing.',
      name: 'fingerPanHint',
      desc: '',
      args: [],
    );
  }

  /// `Cache storage limit`
  String get cacheLimit {
    return Intl.message(
      'Cache storage limit',
      name: 'cacheLimit',
      desc: '',
      args: [],
    );
  }

  /// `Old confirmed copies are removed first. Unsaved working copies are excluded from automatic cache trimming.`
  String get cacheLimitDescription {
    return Intl.message(
      'Old confirmed copies are removed first. Unsaved working copies are excluded from automatic cache trimming.',
      name: 'cacheLimitDescription',
      desc: '',
      args: [],
    );
  }

  /// `Unlimited`
  String get cacheUnlimited {
    return Intl.message(
      'Unlimited',
      name: 'cacheUnlimited',
      desc: '',
      args: [],
    );
  }

  /// `Exporting PDF...`
  String get exportingPdf {
    return Intl.message(
      'Exporting PDF...',
      name: 'exportingPdf',
      desc: '',
      args: [],
    );
  }

  /// `Still saving. Keep this notebook open until the operation finishes.`
  String get stillSaving {
    return Intl.message(
      'Still saving. Keep this notebook open until the operation finishes.',
      name: 'stillSaving',
      desc: '',
      args: [],
    );
  }

  /// `The notebook changed in storage. Save a separate copy to protect both versions.`
  String get notebookEditConflict {
    return Intl.message(
      'The notebook changed in storage. Save a separate copy to protect both versions.',
      name: 'notebookEditConflict',
      desc: '',
      args: [],
    );
  }

  /// ` (before the interrupted save)`
  String get safOriginalCopy {
    return Intl.message(
      ' (before the interrupted save)',
      name: 'safOriginalCopy',
      desc: '',
      args: [],
    );
  }

  /// ` (pending save)`
  String get safEditedCopy {
    return Intl.message(
      ' (pending save)',
      name: 'safEditedCopy',
      desc: '',
      args: [],
    );
  }

  /// `The document provider did not confirm the save. Recovery copies are stored on this device. Reopen the app to recover them, then use Save As.`
  String get safSaveFailed {
    return Intl.message(
      'The document provider did not confirm the save. Recovery copies are stored on this device. Reopen the app to recover them, then use Save As.',
      name: 'safSaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `The notebook was saved, but its thumbnail could not be updated.`
  String get thumbnailSaveWarning {
    return Intl.message(
      'The notebook was saved, but its thumbnail could not be updated.',
      name: 'thumbnailSaveWarning',
      desc: '',
      args: [],
    );
  }

  /// `Zoom`
  String get zoomControls {
    return Intl.message('Zoom', name: 'zoomControls', desc: '', args: []);
  }

  /// `Zoom out`
  String get zoomOut {
    return Intl.message('Zoom out', name: 'zoomOut', desc: '', args: []);
  }

  /// `Fit width`
  String get fitWidth {
    return Intl.message('Fit width', name: 'fitWidth', desc: '', args: []);
  }

  /// `Zoom in`
  String get zoomIn {
    return Intl.message('Zoom in', name: 'zoomIn', desc: '', args: []);
  }

  /// `Undo last operation`
  String get undoLastOperation {
    return Intl.message(
      'Undo last operation',
      name: 'undoLastOperation',
      desc: '',
      args: [],
    );
  }

  /// `Search title, path, or PDF background`
  String get recentSearch {
    return Intl.message(
      'Search title, path, or PDF background',
      name: 'recentSearch',
      desc: '',
      args: [],
    );
  }

  /// `Clear search`
  String get recentClearSearch {
    return Intl.message(
      'Clear search',
      name: 'recentClearSearch',
      desc: '',
      args: [],
    );
  }

  /// `Storage provider`
  String get recentProviderFilter {
    return Intl.message(
      'Storage provider',
      name: 'recentProviderFilter',
      desc: '',
      args: [],
    );
  }

  /// `All storage`
  String get recentAllProviders {
    return Intl.message(
      'All storage',
      name: 'recentAllProviders',
      desc: '',
      args: [],
    );
  }

  /// `Sort by`
  String get recentSortLabel {
    return Intl.message('Sort by', name: 'recentSortLabel', desc: '', args: []);
  }

  /// `Recently opened`
  String get recentSortOpened {
    return Intl.message(
      'Recently opened',
      name: 'recentSortOpened',
      desc: '',
      args: [],
    );
  }

  /// `Modified: newest first`
  String get recentSortNewest {
    return Intl.message(
      'Modified: newest first',
      name: 'recentSortNewest',
      desc: '',
      args: [],
    );
  }

  /// `Modified: oldest first`
  String get recentSortOldest {
    return Intl.message(
      'Modified: oldest first',
      name: 'recentSortOldest',
      desc: '',
      args: [],
    );
  }

  /// `Title: A–Z`
  String get recentSortAZ {
    return Intl.message('Title: A–Z', name: 'recentSortAZ', desc: '', args: []);
  }

  /// `Title: Z–A`
  String get recentSortZA {
    return Intl.message('Title: Z–A', name: 'recentSortZA', desc: '', args: []);
  }

  /// `No recent documents match these filters.`
  String get recentNoMatches {
    return Intl.message(
      'No recent documents match these filters.',
      name: 'recentNoMatches',
      desc: '',
      args: [],
    );
  }

  /// `Clear filters`
  String get recentClearFilters {
    return Intl.message(
      'Clear filters',
      name: 'recentClearFilters',
      desc: '',
      args: [],
    );
  }

  /// `Unavailable`
  String get recentProviderUnavailable {
    return Intl.message(
      'Unavailable',
      name: 'recentProviderUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Library`
  String get sidebarLibrary {
    return Intl.message('Library', name: 'sidebarLibrary', desc: '', args: []);
  }

  /// `Recent files`
  String get sidebarRecent {
    return Intl.message(
      'Recent files',
      name: 'sidebarRecent',
      desc: '',
      args: [],
    );
  }

  /// `Storage`
  String get sidebarStorage {
    return Intl.message('Storage', name: 'sidebarStorage', desc: '', args: []);
  }

  /// `Local Device`
  String get sidebarLocalDevice {
    return Intl.message(
      'Local Device',
      name: 'sidebarLocalDevice',
      desc: '',
      args: [],
    );
  }

  /// `Appearance`
  String get settingsAppearanceSection {
    return Intl.message(
      'Appearance',
      name: 'settingsAppearanceSection',
      desc: '',
      args: [],
    );
  }

  /// `Theme`
  String get settingsTheme {
    return Intl.message('Theme', name: 'settingsTheme', desc: '', args: []);
  }

  /// `Dark`
  String get settingsThemeDark {
    return Intl.message('Dark', name: 'settingsThemeDark', desc: '', args: []);
  }

  /// `Light`
  String get settingsThemeLight {
    return Intl.message(
      'Light',
      name: 'settingsThemeLight',
      desc: '',
      args: [],
    );
  }

  /// `System`
  String get settingsThemeSystem {
    return Intl.message(
      'System',
      name: 'settingsThemeSystem',
      desc: '',
      args: [],
    );
  }

  /// `The theme was applied, but could not be saved.`
  String get settingsThemeSaveFailed {
    return Intl.message(
      'The theme was applied, but could not be saved.',
      name: 'settingsThemeSaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Cache`
  String get settingsCacheSection {
    return Intl.message(
      'Cache',
      name: 'settingsCacheSection',
      desc: '',
      args: [],
    );
  }

  /// `Cloud providers`
  String get settingsCloudSection {
    return Intl.message(
      'Cloud providers',
      name: 'settingsCloudSection',
      desc: '',
      args: [],
    );
  }

  /// `Drawing`
  String get settingsDrawingSection {
    return Intl.message(
      'Drawing',
      name: 'settingsDrawingSection',
      desc: '',
      args: [],
    );
  }

  /// `Unavailable pending Google API approval`
  String get googleDrivePendingApproval {
    return Intl.message(
      'Unavailable pending Google API approval',
      name: 'googleDrivePendingApproval',
      desc: '',
      args: [],
    );
  }

  /// `Website: robol.it/xournalpp`
  String get aboutWebsite {
    return Intl.message(
      'Website: robol.it/xournalpp',
      name: 'aboutWebsite',
      desc: '',
      args: [],
    );
  }

  /// `Privacy policy`
  String get aboutPrivacyPolicy {
    return Intl.message(
      'Privacy policy',
      name: 'aboutPrivacyPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Terms of use`
  String get aboutTermsOfUse {
    return Intl.message(
      'Terms of use',
      name: 'aboutTermsOfUse',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'de'),
      Locale.fromSubtags(languageCode: 'pt'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
