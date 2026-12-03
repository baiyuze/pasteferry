import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../i18n.dart';
import '../icons.dart';
import '../main.dart' show AppScope;
import '../pages/devices_page.dart' show platformIcon;
import '../pages/official_service_page.dart' show OfficialServiceAllowance;
import '../pages/official_service_toggle.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'devices_tab.dart' show mobileConnectionStatus;
import 'ui.dart';

class ServiceTab extends StatefulWidget {
  const ServiceTab({super.key});

  @override
  State<ServiceTab> createState() => _ServiceTabState();
}

class _ServiceTabState extends State<ServiceTab> {
  bool _saving = false;

  Future<void> _setEnabled(AppState state, bool enabled) async {
    setState(() => _saving = true);
    try {
      await setOfficialService(context, state, enabled);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = context.l10n;
    final connected = state.status?.signalingConnected == true;
    final deviceId = state.status?.deviceId ?? state.self?.id ?? '';
    return SafeArea(
      bottom: false,
      child: ListView(
        children: [
          MobileHeader(title: l.officialService),
          MobileGroup(
            children: [
              MobileTile(
                title: l.useOfficialService,
                subtitle: state.officialEnabled
                    ? '${l.officialServiceDesc}\n${connected ? l.connected : l.notConnected}'
                    : l.officialServiceDesc,
                trailing: Switch(
                  value: state.officialEnabled,
                  onChanged: state.config == null || _saving
                      ? null
                      : (enabled) => _setEnabled(state, enabled),
                ),
              ),
            ],
          ),
          if (state.officialEnabled) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
              child: GroupSection(
                title: l.officialToday,
                child: const OfficialServiceAllowance(),
              ),
            ),
            if (state.peers.isNotEmpty)
              MobileGroup(
                title: l.officialRoutes,
                footer: l.officialRoutesFootnote,
                children: [
                  for (final device in state.peers)
                    MobileTile(
                      leading: Icon(platformIcon(device.platform)),
                      title: device.name,
                      subtitle: mobileConnectionStatus(context, device),
                    ),
                ],
              ),
            if (deviceId.isNotEmpty)
              MobileGroup(
                title: l.officialDeviceID,
                children: [
                  MobileTile(
                    title: deviceId,
                    trailing: IconButton(
                      icon: Icon(AppIcons.docOnClipboard),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).copyButtonLabel,
                      onPressed: () =>
                          Clipboard.setData(ClipboardData(text: deviceId)),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
