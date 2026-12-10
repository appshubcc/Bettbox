import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/models.dart';
import 'package:bett_box/state.dart';
import 'package:collection/collection.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' show join;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/app.g.dart';

@riverpod
class RealTunEnable extends _$RealTunEnable with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.appState.realTunEnable;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(realTunEnable: value);
  }
}

@riverpod
class Logs extends _$Logs with AutoDisposeNotifierMixin {
  @override
  FixedList<Log> build() {
    return globalState.appState.logs;
  }

  void addLogs(List<Log> values) {
    if (values.isEmpty) return;
    final next = state.copyWith();
    for (final value in values) {
      next.add(value);
    }
    state = next;
  }

  void mergeHistory(List<Log> history) {
    final next = <Log>{
      ...state.list.where((log) => log.source == LogSource.app),
      ...history,
    }.toList();
    mergeSort(next, compare: (a, b) => a.time.compareTo(b.time));
    state = FixedList(maxLogLength, list: next);
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(logs: value);
  }

  void clearCoreLogs() {
    state = FixedList(
      maxLogLength,
      list: state.list.where((log) => log.source == LogSource.app).toList(),
    );
  }

  void clearLogs() {
    state = FixedList(maxLogLength);
  }
}

@riverpod
class LogsFilter extends _$LogsFilter {
  @override
  LogsFilterState build() {
    return const LogsFilterState();
  }

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void setSource(LogSource? source) {
    state = state.copyWith(source: source);
  }

  void setModule(String? module) {
    state = state.copyWith(module: module);
  }

  void setScope({LogSource? source, String? module}) {
    state = state.copyWith(source: source, module: module);
  }

  void toggleLevel(LogLevel level) {
    final levels = {...state.levels};
    if (!levels.remove(level)) {
      levels.add(level);
    }
    state = state.copyWith(levels: levels);
  }

  void clearFacets() {
    state = LogsFilterState(query: state.query);
  }
}

@riverpod
FilteredLogs filteredLogs(Ref ref) {
  final logs = ref.watch(logsProvider.select((state) => state.list));
  return ref.watch(logsFilterProvider).apply(logs);
}

@riverpod
class Requests extends _$Requests with AutoDisposeNotifierMixin {
  @override
  FixedList<TrackerInfo> build() {
    return globalState.appState.requests;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(requests: value);
  }

  void addRequests(List<TrackerInfo> values) {
    if (values.isEmpty) return;
    final next = state.copyWith();
    for (final value in values) {
      next.add(value);
    }
    state = next;
  }

  void setRequests(List<TrackerInfo> items) {
    final newList = FixedList<TrackerInfo>(maxLength);
    for (final item in items) {
      newList.add(item);
    }
    state = newList;
  }

  void clearRequests() {
    state = FixedList(maxLength);
  }
}

bool _matchTrackerInfo(
  TrackerInfo item,
  String query,
  List<String> keywords,
  bool udpOnly,
) {
  if (udpOnly && item.metadata.network != 'udp') return false;
  if (query.isNotEmpty) {
    final meta = item.metadata;
    final matchesQuery =
        meta.host.toLowerCase().contains(query) ||
        meta.destinationIP.toLowerCase().contains(query) ||
        meta.process.toLowerCase().contains(query) ||
        meta.network.toLowerCase().contains(query) ||
        item.chains.any((c) => c.toLowerCase().contains(query));
    if (!matchesQuery) return false;
  }
  if (keywords.isNotEmpty) {
    final process = item.metadata.process;
    final chains = item.chains;
    final matchesKeywords = keywords.every(
      (kw) => process == kw || chains.contains(kw),
    );
    if (!matchesKeywords) return false;
  }
  return true;
}

final filteredRequestsProvider = Provider<List<TrackerInfo>>((ref) {
  final requests = ref.watch(requestsProvider.select((s) => s.list));
  final query = ref.watch(connectionsSearchProvider).toLowerCase().trim();
  final keywords = ref.watch(connectionsKeywordsProvider);
  final udpOnly = ref.watch(connectionsUdpOnlyProvider);

  return requests
      .where((item) => _matchTrackerInfo(item, query, keywords, udpOnly))
      .toList();
});

@riverpod
class Providers extends _$Providers with AutoDisposeNotifierMixin {
  @override
  List<ExternalProvider> build() {
    return globalState.appState.providers;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(providers: value);
  }

  void setProvider(ExternalProvider? provider) {
    if (provider == null) return;
    final index = state.indexWhere((item) => item.name == provider.name);
    if (index == -1) return;
    state = List.from(state)..[index] = provider;
  }
}

@riverpod
class Packages extends _$Packages with AutoDisposeNotifierMixin {
  @override
  List<Package> build() {
    return globalState.appState.packages;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(packages: value);
  }
}

@riverpod
class SystemBrightness extends _$SystemBrightness
    with AutoDisposeNotifierMixin {
  @override
  Brightness build() {
    return globalState.appState.brightness;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(brightness: value);
  }

  void setState(Brightness value) {
    state = value;
  }
}

@riverpod
class Traffics extends _$Traffics with AutoDisposeNotifierMixin {
  @override
  FixedList<Traffic> build() {
    return globalState.appState.traffics;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(traffics: value);
  }

  void addTraffic(Traffic value) {
    state = state.copyWith()..add(value);
  }

  void clear() {
    state = state.copyWith()..clear();
  }
}

@riverpod
class TotalTraffic extends _$TotalTraffic with AutoDisposeNotifierMixin {
  @override
  Traffic build() {
    return globalState.appState.totalTraffic;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(totalTraffic: value);
  }
}

@riverpod
class LocalNetwork extends _$LocalNetwork with AutoDisposeNotifierMixin {
  @override
  NetworkInfo? build() {
    return globalState.appState.localNetwork;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(localNetwork: value);
  }

  @override
  set state(NetworkInfo? value) {
    super.state = value;
    globalState.appState = globalState.appState.copyWith(localNetwork: state);
  }
}

@riverpod
class RunTime extends _$RunTime with AutoDisposeNotifierMixin {
  @override
  int? build() {
    return globalState.appState.runTime;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(runTime: value);
  }

  bool get isStart {
    return state != null;
  }
}

@riverpod
class ViewSize extends _$ViewSize with AutoDisposeNotifierMixin {
  @override
  Size build() {
    return globalState.appState.viewSize;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(viewSize: value);
  }

  ViewMode get viewMode => utils.getViewMode(state.width);

  bool get isMobileView => viewMode == ViewMode.mobile;
}

@riverpod
double viewWidth(Ref ref) {
  return ref.watch(viewSizeProvider).width;
}

@riverpod
ViewMode viewMode(Ref ref) {
  if (globalState.isAndroidTV) {
    return ViewMode.mobile;
  }
  return utils.getViewMode(ref.watch(viewWidthProvider));
}

@riverpod
bool isMobileView(Ref ref) {
  if (globalState.isAndroidTV) {
    return true;
  }
  return ref.watch(viewModeProvider) == ViewMode.mobile;
}

@riverpod
double viewHeight(Ref ref) {
  return ref.watch(viewSizeProvider).height;
}

@riverpod
class Init extends _$Init with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.appState.isInit;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(isInit: value);
  }
}

@riverpod
class CurrentPageLabel extends _$CurrentPageLabel
    with AutoDisposeNotifierMixin {
  @override
  PageLabel build() {
    return globalState.appState.pageLabel;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(pageLabel: value);
  }
}

@riverpod
class SortNum extends _$SortNum with AutoDisposeNotifierMixin {
  @override
  int build() {
    return globalState.appState.sortNum;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(sortNum: value);
  }

  int add() => state++;
}

@riverpod
class CheckIpNum extends _$CheckIpNum with AutoDisposeNotifierMixin {
  @override
  int build() {
    return globalState.appState.checkIpNum;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(checkIpNum: value);
  }

  int add() => state++;
}

@riverpod
class BackBlock extends _$BackBlock with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.appState.backBlock;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(backBlock: value);
  }
}

@riverpod
class Loading extends _$Loading with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.appState.loading;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(loading: value);
  }
}

@riverpod
class Version extends _$Version with AutoDisposeNotifierMixin {
  @override
  int build() {
    return globalState.appState.version;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(version: value);
  }
}

@riverpod
class Groups extends _$Groups with AutoDisposeNotifierMixin {
  @override
  List<Group> build() {
    return globalState.appState.groups;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(groups: value);
  }
}

@riverpod
class DelayDataSource extends _$DelayDataSource with AutoDisposeNotifierMixin {
  static const _flushDuration = Duration(milliseconds: 300);

  final List<Delay> _pendingDelays = [];
  Timer? _flushTimer;

  @override
  DelayMap build() {
    ref.onDispose(() {
      _flushTimer?.cancel();
      _flushTimer = null;
      final next = _merge(globalState.appState.delayMap);
      if (next != null) {
        globalState.appState = globalState.appState.copyWith(delayMap: next);
      }
    });
    return globalState.appState.delayMap;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(delayMap: value);
  }

  void setDelay(Delay delay) {
    _pendingDelays.add(delay);
    if (delay.value == 0) {
      _flushTimer?.cancel();
      _flushTimer = Timer(Duration.zero, flush);
      return;
    }
    _flushTimer ??= Timer(_flushDuration, flush);
  }

  void flush() {
    _flushTimer?.cancel();
    _flushTimer = null;
    final next = _merge(state);
    if (next != null) {
      state = next;
    }
  }

  void clear() {
    _flushTimer?.cancel();
    _flushTimer = null;
    _pendingDelays.clear();
    state = {};
  }

  void dropTesting() {
    flush();
    if (!state.values.any((delays) => delays.containsValue(0))) return;
    state = {
      for (final MapEntry(:key, :value) in state.entries)
        if (value.values.any((delay) => delay != 0))
          key: {
            for (final entry in value.entries)
              if (entry.value != 0) entry.key: entry.value,
          },
    };
  }

  DelayMap? _merge(DelayMap current) {
    if (_pendingDelays.isEmpty) return null;
    final DelayMap next = Map.of(current);
    final copiedUrls = <String>{};
    for (final delay in _pendingDelays) {
      final current = next[delay.url];
      if (current?[delay.name] == delay.value) continue;
      final urlDelays = copiedUrls.add(delay.url) || current == null
          ? Map.of(current ?? <String, int?>{})
          : current;
      urlDelays[delay.name] = delay.value;
      next[delay.url] = urlDelays;
    }
    _pendingDelays.clear();
    return copiedUrls.isEmpty ? null : next;
  }
}

@riverpod
class SystemUiOverlayStyleState extends _$SystemUiOverlayStyleState
    with AutoDisposeNotifierMixin {
  @override
  SystemUiOverlayStyle build() {
    return globalState.appState.systemUiOverlayStyle;
  }

  @override
  onUpdate(value) {
    globalState.appState = globalState.appState.copyWith(
      systemUiOverlayStyle: value,
    );
  }
}

/// Provider to track if VPN was stopped by Smart Auto Stop feature.
/// This is used to show different notification content when smart-stopped.
@Riverpod(keepAlive: true)
class IsSmartStopped extends _$IsSmartStopped {
  @override
  bool build() {
    return false;
  }

  void set(bool value) {
    state = value;
  }
}

@Riverpod(keepAlive: true)
class ConnectionsUdpOnly extends _$ConnectionsUdpOnly {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

// Connections providers
@Riverpod(keepAlive: true)
class Connections extends _$Connections with NotifierValueMixin {
  @override
  List<TrackerInfo> build() => [];
}

@Riverpod(keepAlive: true)
class ConnectionsSearch extends _$ConnectionsSearch with NotifierValueMixin {
  @override
  String build() => '';
}

@Riverpod(keepAlive: true)
class ConnectionsKeywords extends _$ConnectionsKeywords
    with NotifierValueMixin {
  @override
  List<String> build() => [];
}

@Riverpod(keepAlive: true)
class ConnectionsSort extends _$ConnectionsSort with NotifierValueMixin {
  @override
  ConnectionsSortType build() => ConnectionsSortType.defaultSort;
}

@Riverpod(keepAlive: true)
class AppUpdateState extends _$AppUpdateState with NotifierValueMixin {
  @override
  AppUpdate? build() => null;
}

@Riverpod(keepAlive: true)
class ProfilesSlide extends _$ProfilesSlide {
  static const _idleReset = Duration(minutes: 5);
  DateTime? _leftAt;

  @override
  ({bool showNodes, bool animate}) build() =>
      (showNodes: false, animate: false);

  void show(bool showNodes) {
    if (state.showNodes == showNodes) return;
    state = (showNodes: showNodes, animate: true);
  }

  void toggle() => show(!state.showNodes);

  void leave() => _leftAt ??= DateTime.now();

  void enter() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (leftAt == null ||
        !state.showNodes ||
        DateTime.now().difference(leftAt) < _idleReset) {
      return;
    }
    state = (showNodes: false, animate: false);
  }
}

@Riverpod(keepAlive: true)
class ForceRefreshIcon extends _$ForceRefreshIcon with NotifierValueMixin {
  @override
  bool build() => false;
}

@riverpod
class GeoUpdatingKeys extends _$GeoUpdatingKeys with NotifierValueMixin {
  @override
  Set<String> build() => {};

  void add(String key) => state = {...state, key};

  void remove(String key) => state = Set.of(state)..remove(key);
}

int _compareTrackerInfo(
  ConnectionsSortType sortType,
  TrackerInfo a,
  TrackerInfo b,
) {
  final primary = switch (sortType) {
    ConnectionsSortType.realTimeSpeed =>
      ((b.uploadSpeed ?? 0) + (b.downloadSpeed ?? 0)).compareTo(
        (a.uploadSpeed ?? 0) + (a.downloadSpeed ?? 0),
      ),
    ConnectionsSortType.totalTraffic => (b.upload + b.download).compareTo(
      a.upload + a.download,
    ),
    ConnectionsSortType.defaultSort || ConnectionsSortType.creationTime => 0,
  };
  if (primary != 0) return primary;
  final byStart = b.start.compareTo(a.start);
  if (byStart != 0) return byStart;
  return b.id.compareTo(a.id);
}

final filteredConnectionsProvider = Provider<List<TrackerInfo>>((ref) {
  final connections = ref.watch(connectionsProvider);
  final closed = ref.watch(requestsProvider.select((state) => state.list));
  final query = ref.watch(connectionsSearchProvider).toLowerCase().trim();
  final keywords = ref.watch(connectionsKeywordsProvider);
  final udpOnly = ref.watch(connectionsUdpOnlyProvider);
  final sortType = ref.watch(connectionsSortProvider);
  final closedIds = {for (final item in closed) item.id};

  return connections
      .where(
        (item) =>
            !closedIds.contains(item.id) &&
            _matchTrackerInfo(item, query, keywords, udpOnly),
      )
      .toList()
    ..sort((a, b) => _compareTrackerInfo(sortType, a, b));
});

final filteredAllConnectionsProvider =
    Provider<List<({TrackerInfo info, bool closed})>>((ref) {
      final active = ref.watch(filteredConnectionsProvider);
      final closed = ref.watch(filteredRequestsProvider);
      final sortType = ref.watch(connectionsSortProvider);
      return [
        for (final info in active) (info: info, closed: false),
        for (final info in closed) (info: info, closed: true),
      ]..sort((a, b) => _compareTrackerInfo(sortType, a.info, b.info));
    });

@Riverpod(keepAlive: true)
class Wallpaper extends _$Wallpaper {
  static const _retryDelay = Duration(milliseconds: 500);
  static const _reducedScale = 0.1;

  WallpaperRequest? _request;
  bool _reduced = false;
  (WallpaperRequest?, bool)? _applied;
  Future<void>? _applying;
  WallpaperSpec? _spec;
  WallpaperPicture? _picture;

  /// 当前壁纸文件指纹（路径 + mtime + size），供预模糊纹理缓存做源标识与有效性校验。
  WallpaperSourceInfo _sourceInfo = emptyWallpaperSource;

  @override
  WallpaperFrame? build() {
    ref.onDispose(() => _picture?.image.dispose());
    return null;
  }

  Future<void> update(WallpaperRequest? request) {
    _request = request;
    return _apply();
  }

  Future<void> setReduced(bool reduced) {
    _reduced = reduced;
    return _apply();
  }

  Future<void> settle() async {
    await Future<void>.delayed(Duration.zero);
    await _apply();
  }

  Future<void> _apply() async {
    while (_applied != (_request, _reduced)) {
      await (_applying ??= _renderLatest());
    }
  }

  Future<void> _renderLatest() async {
    final current = (_request, _reduced);
    try {
      await _render(current);
      _applied = current;
    } finally {
      _applying = null;
    }
  }

  Future<void> _render((WallpaperRequest?, bool) current) async {
    final (request, reduced) = current;
    final file = request?.props.file;
    if (request == null || file == null) {
      _replace(null, null);
      state = null;
      return;
    }
    final spec = wallpaperSpecOf(
      join(await appPath.wallpaperPath, file),
      request,
      scale: reduced ? _reducedScale : 1,
    );
    final isChanged = spec != _spec;
    // 每次 layout 前都重新 stat 取壁纸文件指纹（路径 + modified + size）：
    // 同一路径的文件被覆盖、而 spec 没变（spec 只含 path/bounds/blur/saturation/
    // crop/focus）时，既要重载壁纸本体（否则页面还是旧图），也要让 cacheKey 失效
    // （否则会用旧图生成纹理并写成新 key 的缓存）。stat 只是 1 次系统调用。
    final source = await _sourceInfoOf(spec.path);
    // mtime/size 为 0 表示这次没 stat 成功：此时只比 path，避免每次 render 都判变化。
    final sourceChanged =
        source.path != _sourceInfo.path ||
        (source.modifiedMs != 0 &&
            source.modifiedMs != _sourceInfo.modifiedMs) ||
        (source.size != 0 && source.size != _sourceInfo.size);
    if (isChanged || sourceChanged) {
      // 用 _replace 保证新图就绪后按帧末 dispose 旧图（壁纸本体与纹理一起更新）。
      _replace(spec, await _prepare(spec));
      _sourceInfo = source;
    }
    final picture = _picture;
    state = picture == null
        ? null
        : layoutWallpaper(picture, request, source: _sourceInfo);
    if (reduced && (isChanged || sourceChanged)) {
      SchedulerBinding.instance.scheduleForcedFrame();
    }
  }

  /// 壁纸文件指纹：`(path, modifiedMs, size)`。读不到 stat 时 mtime/size 记 0。
  Future<WallpaperSourceInfo> _sourceInfoOf(String path) async {
    try {
      final stat = await File(path).stat();
      return (
        path: path,
        modifiedMs: stat.modified.millisecondsSinceEpoch,
        size: stat.size,
      );
    } catch (error) {
      commonPrint.warn('Wallpaper source stat failed: $error');
      return (path: path, modifiedMs: 0, size: 0);
    }
  }

  void _replace(WallpaperSpec? spec, WallpaperPicture? picture) {
    final previous = _picture;
    _spec = spec;
    _picture = picture;
    if (previous == null) return;
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => previous.image.dispose(),
    );
  }

  Future<WallpaperPicture?> _prepare(WallpaperSpec spec) async {
    if (!await File(spec.path).exists()) return null;
    try {
      return await prepareWallpaper(spec);
    } catch (e) {
      commonPrint.warn('Render wallpaper failed: $e');
    }
    await Future.delayed(_retryDelay);
    try {
      return await prepareWallpaper(spec);
    } catch (e) {
      commonPrint.error('Render wallpaper retry failed: $e');
      return null;
    }
  }
}

@riverpod
Future<IconSet> builtInIconSet(Ref ref) async {
  final index = await ManagedScript.catalog();
  return routeIconSet(index.catalog);
}

@Riverpod(keepAlive: true)
class IconSets extends _$IconSets {
  @override
  Future<List<IconSet>> build() => IconSetStore.instance.read();

  Future<({String name, List<IconSetIcon> icons})> _parse(
    String content,
  ) async {
    try {
      return await Isolate.run(() => parseIconSet(content));
    } on FormatException {
      throw appLocalizations.invalidIconSet;
    }
  }

  String _nameOf(String parsed, String fallback) {
    final name = parsed.isNotEmpty ? parsed : iconFileStem(fallback);
    return name.isNotEmpty ? name : appLocalizations.iconSets;
  }

  Future<void> _put(IconSet iconSet) async {
    final current = await future;
    final index = current.indexWhere((item) => item.id == iconSet.id);
    final next = [...current];
    if (index < 0) {
      next.add(iconSet);
    } else {
      next[index] = iconSet;
    }
    state = AsyncData(next);
    await IconSetStore.instance.write(next);
  }

  Future<IconSet> importUrl(String url) async {
    final response = await request.getTextResponseForUrl(url);
    final parsed = await _parse('${response.data ?? ''}');
    final current = await future;
    final existing = current.firstWhereOrNull((item) => item.url == url);
    final iconSet =
        (existing ??
                IconSet(
                  id: utils.id,
                  name: _nameOf(parsed.name, Uri.parse(url).path),
                  url: url,
                ))
            .copyWith(icons: parsed.icons, lastUpdateTime: DateTime.now());
    await _put(iconSet);
    return iconSet;
  }

  Future<IconSet> importContent(String fileName, String content) async {
    final parsed = await _parse(content);
    final iconSet = IconSet(
      id: utils.id,
      name: _nameOf(parsed.name, fileName),
      icons: parsed.icons,
      lastUpdateTime: DateTime.now(),
    );
    await _put(iconSet);
    return iconSet;
  }

  Future<void> delete(String id) async {
    final next = [
      for (final item in await future)
        if (item.id != id) item,
    ];
    state = AsyncData(next);
    await IconSetStore.instance.write(next);
  }
}
