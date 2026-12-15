import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'controller.dart';

/// Controller for managing text search functionality in [CodeForge].
///
/// This controller handles searching for text, navigating through matches,
/// and highlighting results in the editor.
class FindController extends ChangeNotifier {
  // A regex can match across the lines an edit touched, so once typing
  // pauses it searches the whole text again.
  static const _regexResearchDelay = Duration(milliseconds: 300);
  static const _inputDebounceDelay = Duration(milliseconds: 80);
  static const _maxResearchedLines = 2000;
  static final _emptyMatches = Uint32List(0);

  final CodeForgeController _codeController;

  Uint32List _matches = _emptyMatches;
  int _currentMatchIndex = -1;
  bool _isRegex = false;
  bool _caseSensitive = false;
  bool _matchWholeWord = false;
  String _lastQuery = '';
  String _lastInputText = '';
  bool _isActive = false;
  bool _isReplaceMode = false;

  TextRange? _edited;
  Timer? _researchTimer;
  Timer? _inputDebounceTimer;

  // An empty match, as `$` finds, is found at the caret again once replaced.
  int? _emptyMatchReplacedAt;

  final TextEditingController findInputController = TextEditingController();
  final TextEditingController replaceInputController = TextEditingController();
  final FocusNode findInputFocusNode = FocusNode();
  final FocusNode replaceInputFocusNode = FocusNode();

  /// Creates a [FindController] associated with the given [CodeForgeController].
  FindController(this._codeController) {
    _codeController
      ..addEditListener(_onEdit)
      ..addListener(_onCodeControllerChanged);
    findInputController.addListener(_onFindInputChanged);
  }

  void _onFindInputChanged() {
    final text = findInputController.text;
    if (text == _lastInputText) return;
    _lastInputText = text;
    _emptyMatchReplacedAt = null;
    _inputDebounceTimer?.cancel();
    _inputDebounceTimer = null;
    if (!_isActive) {
      _lastQuery = text;
      return;
    }
    if (text.isEmpty) {
      find('');
      return;
    }
    _inputDebounceTimer = Timer(_inputDebounceDelay, () {
      _inputDebounceTimer = null;
      if (_isActive) find(text);
    });
  }

  void flushPendingSearch() {
    final timer = _inputDebounceTimer;
    if (timer == null) return;
    timer.cancel();
    _inputDebounceTimer = null;
    find(findInputController.text);
  }

  @override
  void dispose() {
    _researchTimer?.cancel();
    _inputDebounceTimer?.cancel();
    _codeController
      ..removeEditListener(_onEdit)
      ..removeListener(_onCodeControllerChanged);
    findInputController.removeListener(_onFindInputChanged);
    findInputController.dispose();
    replaceInputController.dispose();
    findInputFocusNode.dispose();
    replaceInputFocusNode.dispose();
    super.dispose();
  }

  bool get _tracksEdits => _isActive && _lastQuery.isNotEmpty;

  // The touched lines are searched once the controller notifies, so a burst
  // of edits costs one search.
  void _onEdit(int offset, int removed, int inserted) {
    if (!_tracksEdits) return;
    final delta = inserted - removed;
    final oldEnd = offset + removed;
    final old = _matches;
    final oldLen = old.length;
    if (oldLen > 0) {
      var kept = 0;
      for (var i = 0; i < oldLen; i += 2) {
        if (old[i + 1] <= offset || old[i] >= oldEnd) {
          kept += 2;
        }
      }
      if (kept == 0) {
        _matches = _emptyMatches;
      } else {
        final next = Uint32List(kept);
        var out = 0;
        for (var i = 0; i < oldLen; i += 2) {
          final start = old[i];
          final end = old[i + 1];
          if (end <= offset) {
            next[out++] = start;
            next[out++] = end;
          } else if (start >= oldEnd) {
            next[out++] = start + delta;
            next[out++] = end + delta;
          }
        }
        _matches = next;
      }
    }
    int moved(int position) => position <= offset
        ? position
        : position >= oldEnd
        ? position + delta
        : offset + inserted;
    final edited = _edited;
    _edited = TextRange(
      start: edited == null ? offset : min(moved(edited.start), offset),
      end: edited == null
          ? offset + inserted
          : max(moved(edited.end), offset + inserted),
    );
  }

  void _onCodeControllerChanged() {
    final edited = _edited;
    if (edited == null) return;
    _edited = null;
    if (!_tracksEdits) return;
    if (!_searchLines(edited) && _isRegex) {
      _researchTimer?.cancel();
      _researchTimer = Timer(_regexResearchDelay, () {
        if (_tracksEdits) _reperformSearch();
      });
    }
  }

  /// Whether the search covered the whole text.
  bool _searchLines(TextRange edited) {
    final controller = _codeController;
    final firstLine = controller.getLineAtOffset(edited.start);
    final lastLine = controller.getLineAtOffset(edited.end);
    if (lastLine - firstLine > _maxResearchedLines) {
      _reperformSearch();
      return true;
    }
    final start = controller.getLineStartOffset(firstLine);
    final end = lastLine + 1 < controller.lineCount
        ? controller.getLineStartOffset(lastLine + 1) - 1
        : controller.length;
    final ends = _searchRange(start, end);
    if (ends == null) return true;
    final from = _firstMatchFrom(start);
    final count = matchCount;
    var to = from;
    while (to < count && _matches[to << 1] <= end) {
      to++;
    }
    final prefixLen = from << 1;
    final suffixStart = to << 1;
    final suffixLen = _matches.length - suffixStart;
    final totalLen = prefixLen + ends.length + suffixLen;
    if (totalLen == 0) {
      _matches = _emptyMatches;
    } else {
      final merged = Uint32List(totalLen);
      if (prefixLen > 0) {
        merged.setRange(0, prefixLen, _matches, 0);
      }
      for (var i = 0; i < ends.length; i++) {
        merged[prefixLen + i] = start + ends[i];
      }
      if (suffixLen > 0) {
        merged.setRange(
          prefixLen + ends.length,
          totalLen,
          _matches,
          suffixStart,
        );
      }
      _matches = merged;
    }
    _selectMatchAtCaret();
    _updateHighlights();
    return firstLine == 0 && lastLine == controller.lineCount - 1;
  }

  int _firstMatchFrom(int offset) {
    var low = 0, high = matchCount;
    while (low < high) {
      final mid = (low + high) >> 1;
      if (_matches[mid << 1] < offset) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }

  void _selectMatchAtCaret() {
    final count = matchCount;
    if (count == 0) {
      _currentMatchIndex = -1;
      return;
    }
    final caret = _codeController.selection.start;
    final index = _firstMatchFrom(
      caret == _emptyMatchReplacedAt ? caret + 1 : caret,
    );
    _currentMatchIndex = index < count ? index : 0;
  }

  /// The matches in scalar values, or null when the query is no valid regex.
  Uint32List? _searchRange(int start, int end) {
    return _codeController.findMatchesInRange(
      start,
      end,
      pattern: _lastQuery,
      isRegex: _isRegex,
      caseSensitive: _caseSensitive,
      wholeWord: _matchWholeWord,
    );
  }

  /// The number of matches found for the current query.
  int get matchCount => _matches.length >> 1;

  /// The current match index (0-based) or -1 if no match is selected.
  int get currentMatchIndex => _currentMatchIndex;

  /// The case sensitivity of the search.
  bool get caseSensitive => _caseSensitive;

  /// Whether the search uses regular expressions.
  bool get isRegex => _isRegex;

  /// Whether the search matches whole words only.
  bool get matchWholeWord => _matchWholeWord;

  /// Whether the finder is currently active/visible.
  bool get isActive => _isActive;

  /// Whether the replace mode is active.
  bool get isReplaceMode => _isReplaceMode;

  /// Sets the case sensitivity of the search.
  set caseSensitive(bool value) {
    if (_caseSensitive == value) return;
    _caseSensitive = value;
    _reperformSearch();
    notifyListeners();
  }

  /// Sets whether the search uses regular expressions.
  set isRegex(bool value) {
    if (_isRegex == value) return;
    _isRegex = value;
    _reperformSearch();
    notifyListeners();
  }

  /// Sets whether the search matches whole words only.
  set matchWholeWord(bool value) {
    if (_matchWholeWord == value) return;
    _matchWholeWord = value;
    _reperformSearch();
    notifyListeners();
  }

  /// Sets whether the finder is currently active/visible.
  set isActive(bool value) {
    if (_isActive == value) return;
    _isActive = value;
    _adoptPendingInput();
    if (_isActive) {
      Future.microtask(() => findInputFocusNode.requestFocus());
      if (_lastQuery.isNotEmpty) {
        _reperformSearch();
      }
    } else {
      _clearMatches();
    }
    notifyListeners();
  }

  /// Sets whether the replace mode is active.
  set isReplaceMode(bool value) {
    if (_isReplaceMode == value) return;
    _isReplaceMode = value;
    notifyListeners();
  }

  /// Opens the panel, or focuses its field again when it is already open.
  void show({bool replace = false}) {
    final selected = _codeController.selectedText;
    final hasSelection = selected.isNotEmpty && !selected.contains('\n');
    if (hasSelection) {
      _lastInputText = selected;
      _lastQuery = selected;
      _inputDebounceTimer?.cancel();
      _inputDebounceTimer = null;
      findInputController.text = selected;
    }
    if (_isActive) {
      findInputFocusNode.requestFocus();
      if (hasSelection) find(selected);
    } else {
      isActive = true;
    }
    isReplaceMode = replace;
  }

  void hide() {
    isReplaceMode = false;
    isActive = false;
  }

  void toggleReplaceMode() {
    isReplaceMode = !isReplaceMode;
  }

  void toggleCaseSensitive() {
    caseSensitive = !caseSensitive;
  }

  void toggleRegex() {
    isRegex = !isRegex;
  }

  void _adoptPendingInput() {
    final timer = _inputDebounceTimer;
    if (timer == null) return;
    timer.cancel();
    _inputDebounceTimer = null;
    _lastQuery = findInputController.text;
  }

  void _reperformSearch() {
    _adoptPendingInput();
    if (_lastQuery.isNotEmpty) {
      find(_lastQuery, scrollToMatch: false);
    }
  }

  /// Performs a text search.
  ///
  /// [query] is the text to search for.
  /// [scrollToMatch] determines if the editor should scroll to the selected match.
  void find(String query, {bool scrollToMatch = true}) {
    _lastQuery = query;
    _inputDebounceTimer?.cancel();
    _inputDebounceTimer = null;
    _researchTimer?.cancel();
    _edited = null;

    if (query.isEmpty) {
      _clearMatches();
      return;
    }

    _matches = _searchRange(0, _codeController.length) ?? _emptyMatches;
    _selectMatchAtCaret();
    if (scrollToMatch) _scrollToCurrentMatch();
    _updateHighlights();
  }

  /// Moves to the next match.
  void next() {
    flushPendingSearch();
    final count = matchCount;
    if (count == 0) return;
    _currentMatchIndex = (_currentMatchIndex + 1) % count;
    _scrollToCurrentMatch();
    _updateCurrentMatch();
  }

  /// Moves to the previous match.
  void previous() {
    flushPendingSearch();
    final count = matchCount;
    if (count == 0) return;
    _currentMatchIndex = (_currentMatchIndex - 1 + count) % count;
    _scrollToCurrentMatch();
    _updateCurrentMatch();
  }

  /// Replaces the currently selected match with the text in [replaceInputController].
  void replace() {
    flushPendingSearch();
    _codeController.commitComposition();
    final count = matchCount;
    if (_currentMatchIndex < 0 || _currentMatchIndex >= count) return;

    final start = _matches[_currentMatchIndex << 1];
    final end = _matches[(_currentMatchIndex << 1) + 1];
    final replacement = CodeForgeController.normalizeLineBreaks(
      replaceInputController.text,
    );
    final isEmpty = start == end;
    if (isEmpty && replacement.isEmpty) return next();
    _emptyMatchReplacedAt = isEmpty ? start + replacement.runes.length : null;
    _codeController.replaceRange(start, end, replacement);
  }

  /// Replaces all matches with the text in [replaceInputController].
  void replaceAll() {
    flushPendingSearch();
    _codeController.commitComposition();
    if (matchCount == 0) return;
    _codeController.replaceAllMatches(
      pattern: _lastQuery,
      isRegex: _isRegex,
      caseSensitive: _caseSensitive,
      wholeWord: _matchWholeWord,
      replacement: replaceInputController.text,
    );
    _reperformSearch();
  }

  void _clearMatches() {
    _matches = _emptyMatches;
    _currentMatchIndex = -1;
    _updateHighlights();
  }

  void _scrollToCurrentMatch() {
    final count = matchCount;
    if (_currentMatchIndex >= 0 && _currentMatchIndex < count) {
      final start = _matches[_currentMatchIndex << 1];
      final matchLine = _codeController.getLineAtOffset(start);
      _codeController.selection = TextSelection.collapsed(offset: start);

      try {
        _codeController.scrollToLine(matchLine);
      } on StateError {
        //
      }
    }
  }

  void _updateHighlights() {
    _codeController.setSearchMatches(_matches, _currentMatchIndex);
    notifyListeners();
  }

  void _updateCurrentMatch() {
    _codeController.setCurrentSearchMatch(_currentMatchIndex);
    notifyListeners();
  }
}

class SearchHighlight {
  final int start;
  final int end;
  final bool isCurrentMatch;

  const SearchHighlight({
    required this.start,
    required this.end,
    this.isCurrentMatch = false,
  });
}
