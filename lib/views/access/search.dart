part of '../access.dart';

class AccessControlSearchDelegate extends SearchDelegate<dynamic> {
  List<String> acceptList = [];
  List<String> rejectList = [];

  AccessControlSearchDelegate({
    required this.acceptList,
    required this.rejectList,
  });

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        onPressed: () {
          if (query.isEmpty) {
            close(context, null);
            return;
          }
          query = '';
        },
        icon: const AppIcon(Icons.clear),
      ),
      const SizedBox(width: 8),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () {
        close(context, null);
      },
      icon: const AppIcon(Icons.arrow_back),
    );
  }

  void _handleSelected(
    WidgetRef ref,
    Set<String> selectedSet,
    Package package,
    bool? value,
  ) {
    final newSelectedSet = Set<String>.of(selectedSet);
    if (value == true) {
      newSelectedSet.add(package.packageName);
    } else {
      newSelectedSet.remove(package.packageName);
    }
    final valueList = newSelectedSet.toList();
    ref.read(vpnSettingProvider.notifier).updateState((state) {
      final currentManualList = state.accessControl.manualList;
      final newManualList =
          value == false && currentManualList.contains(package.packageName)
          ? currentManualList.where((e) => e != package.packageName).toList()
          : currentManualList;
      return switch (state.accessControl.mode ==
          AccessControlMode.acceptSelected) {
        true => state.copyWith.accessControl(
          acceptList: valueList,
          manualList: newManualList,
        ),
        false => state.copyWith.accessControl(
          rejectList: valueList,
          manualList: newManualList,
        ),
      };
    });
  }

  Widget _packageList() {
    final lowQuery = query.toLowerCase();
    return Consumer(
      builder: (context, ref, _) {
        final (packages, isAccessControl, currentList) = ref.watch(
          packageListSelectorStateProvider.select(
            (state) => (
              state.getSortList(
                state.accessControl.mode == AccessControlMode.acceptSelected
                    ? acceptList
                    : rejectList,
              ),
              state.accessControl.enable,
              state.accessControl.currentList,
            ),
          ),
        );

        // Search filter (inside Consumer, auto-responds to query changes)
        final queryPackages = query.isEmpty
            ? packages
            : packages
                  .where(
                    (package) =>
                        package.label.toLowerCase().contains(lowQuery) ||
                        package.packageName.contains(lowQuery),
                  )
                  .toList();

        final currentSet = currentList.toSet();
        final selectedSet = <String>{};
        for (final package in packages) {
          if (currentSet.contains(package.packageName)) {
            selectedSet.add(package.packageName);
          }
        }

        return DisabledMask(
          status: !isAccessControl,
          child: ListView.builder(
            itemCount: queryPackages.length,
            itemExtent: 72,
            itemBuilder: (_, index) {
              final package = queryPackages[index];
              return PackageListItem(
                key: Key(package.packageName),
                package: package,
                value: selectedSet.contains(package.packageName),
                isActive: isAccessControl,
                onChanged: (value) {
                  _handleSelected(ref, selectedSet, package, value);
                },
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _packageList();
  }
}
