import 'package:bett_box/common/common.dart';
import 'package:bett_box/manager/kill_switch_manager.dart';
import 'package:bett_box/providers/providers.dart';
import 'package:bett_box/state.dart';
import 'package:bett_box/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Turn the Kill Switch off and remove every WFP rule.
Future<void> disableKillSwitch(WidgetRef ref) async {
  ref
      .read(vpnSettingProvider.notifier)
      .updateState((state) => state.copyWith(killSwitchEnabled: false));
  await killSwitchManager.sync();
}

Future<void> _resetKillSwitch(WidgetRef ref) async {
  final confirmed = await globalState.showMessage(
    title: appLocalizations.killSwitchReset,
    message: TextSpan(text: appLocalizations.killSwitchResetConfirm),
  );
  if (confirmed != true) {
    return;
  }
  // Reset also turns the Kill Switch off so nothing re-arms it on the next
  // core restart.
  ref
      .read(vpnSettingProvider.notifier)
      .updateState((state) => state.copyWith(killSwitchEnabled: false));
  final reset = await killSwitchManager.reset();
  if (!reset) {
    final error = killSwitchManager.snapshot.value.error;
    final message = error == null || error.isEmpty
        ? appLocalizations.killSwitchResetFailed
        : '${appLocalizations.killSwitchResetFailed} $error';
    globalState.showNotifier(message);
    return;
  }
  globalState.showNotifier(appLocalizations.killSwitchResetDone);
}

String _phaseLabel(KillSwitchPhase phase) => switch (phase) {
  KillSwitchPhase.inactive => appLocalizations.killSwitchStatusInactive,
  KillSwitchPhase.armed => appLocalizations.killSwitchStatusArmed,
  KillSwitchPhase.lockedDown => appLocalizations.killSwitchStatusLockedDown,
};

Color _phaseColor(BuildContext context, KillSwitchPhase phase) {
  final colorScheme = context.colorScheme;
  return switch (phase) {
    KillSwitchPhase.inactive => colorScheme.outline,
    KillSwitchPhase.armed => colorScheme.primary,
    KillSwitchPhase.lockedDown => colorScheme.error,
  };
}

/// Master toggle.
class KillSwitchItem extends ConsumerWidget {
  const KillSwitchItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(
      vpnSettingProvider.select((state) => state.killSwitchEnabled),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.killSwitch),
      subtitle: Text(appLocalizations.killSwitchDesc),
      delegate: SwitchDelegate(
        value: enabled,
        onChanged: (value) async {
          if (value) {
            final ready = await killSwitchManager.prepareEnable();
            if (!ready) {
              return;
            }
          }
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(killSwitchEnabled: value));
          await killSwitchManager.sync();
        },
      ),
    );
  }
}

/// Live status: Inactive / Armed / Locked Down.
class KillSwitchStatusItem extends ConsumerWidget {
  const KillSwitchStatusItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tunEnabled = ref.watch(
      patchClashConfigProvider.select((state) => state.tun.enable),
    );
    return ValueListenableBuilder<KillSwitchSnapshot>(
      valueListenable: killSwitchManager.snapshot,
      builder: (context, snapshot, _) {
        final color = _phaseColor(context, snapshot.phase);
        final status = snapshot.status;
        final String message;
        if (snapshot.error != null) {
          message = snapshot.error!;
        } else if (snapshot.phase != KillSwitchPhase.inactive) {
          message = [
            status.mode,
            '${status.filterCount} WFP',
            if (!status.tunBound) appLocalizations.killSwitchTunUnbound,
          ].join(' · ');
        } else if (!snapshot.supported) {
          message = appLocalizations.killSwitchHelperUnavailable;
        } else if (!tunEnabled) {
          message = appLocalizations.killSwitchTunOffTip;
        } else if (snapshot.enabled) {
          message = appLocalizations.killSwitchWaitingTip;
        } else {
          message = '';
        }
        return ListItem(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Flexible(child: Text(_phaseLabel(snapshot.phase))),
            ],
          ),
          subtitle: message.isEmpty ? null : Text(message),
          trailing: snapshot.isLockedDown
              ? TextButton(
                  onPressed: killSwitchReconnect,
                  child: Text(appLocalizations.killSwitchReconnect),
                )
              : null,
        );
      },
    );
  }
}

class KillSwitchAllowLanItem extends ConsumerWidget {
  const KillSwitchAllowLanItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowLan = ref.watch(
      vpnSettingProvider.select((state) => state.killSwitchAllowLan),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.killSwitchAllowLan),
      subtitle: Text(appLocalizations.killSwitchAllowLanDesc),
      delegate: SwitchDelegate(
        value: allowLan,
        onChanged: (value) async {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(killSwitchAllowLan: value),
              );
          await killSwitchManager.sync();
        },
      ),
    );
  }
}

class KillSwitchAutoCutoffItem extends ConsumerWidget {
  const KillSwitchAutoCutoffItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final autoCutoff = ref.watch(
      vpnSettingProvider.select((state) => state.killSwitchAutoCutoff),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.killSwitchAutoCutoff),
      subtitle: Text(appLocalizations.killSwitchAutoCutoffDesc),
      delegate: SwitchDelegate(
        value: autoCutoff,
        onChanged: (value) async {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(killSwitchAutoCutoff: value),
              );
          await killSwitchManager.sync();
        },
      ),
    );
  }
}

class KillSwitchStrictModeItem extends ConsumerWidget {
  const KillSwitchStrictModeItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strictMode = ref.watch(
      vpnSettingProvider.select((state) => state.killSwitchStrictMode),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.killSwitchStrictMode),
      subtitle: Text(appLocalizations.killSwitchStrictModeDesc),
      delegate: SwitchDelegate(
        value: strictMode,
        onChanged: (value) async {
          if (value) {
            final confirmed = await globalState.showMessage(
              title: appLocalizations.killSwitchStrictMode,
              message: TextSpan(
                text: appLocalizations.killSwitchStrictModeConfirm,
              ),
            );
            if (confirmed != true) {
              return;
            }
          }
          ref
              .read(vpnSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(killSwitchStrictMode: value),
              );
          await killSwitchManager.sync();
        },
      ),
    );
  }
}

class KillSwitchResetItem extends ConsumerWidget {
  const KillSwitchResetItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListItem(
      title: Text(appLocalizations.killSwitchReset),
      subtitle: Text(appLocalizations.killSwitchResetDesc),
      trailing: const AppIcon(Icons.replay),
      onTap: () => _resetKillSwitch(ref),
    );
  }
}

/// Settings section, shown on Windows only.
List<Widget> killSwitchSection() => generateSection(
  title: appLocalizations.killSwitch,
  items: const [
    KillSwitchItem(),
    KillSwitchStatusItem(),
    KillSwitchAllowLanItem(),
    KillSwitchAutoCutoffItem(),
    KillSwitchStrictModeItem(),
    KillSwitchResetItem(),
  ],
);

/// Persistent banner shown while the Kill Switch has cut internet access.
class KillSwitchBanner extends ConsumerWidget {
  const KillSwitchBanner({super.key, this.listenable});

  /// State source; defaults to the global Kill Switch manager.
  final ValueListenable<KillSwitchSnapshot>? listenable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<KillSwitchSnapshot>(
      valueListenable: listenable ?? killSwitchManager.snapshot,
      builder: (context, snapshot, _) {
        if (!snapshot.isLockedDown) {
          return const SizedBox.shrink();
        }
        final colorScheme = context.colorScheme;
        return Material(
          color: colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                AppIcon(
                  Icons.shield_outlined,
                  color: colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        appLocalizations.killSwitchLockdownTitle,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onErrorContainer,
                        ),
                      ),
                      Text(
                        appLocalizations.killSwitchLockdownDesc,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onErrorContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: killSwitchReconnect,
                  child: Text(appLocalizations.killSwitchReconnect),
                ),
                TextButton(
                  onPressed: () => disableKillSwitch(ref),
                  child: Text(appLocalizations.killSwitchDisable),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
