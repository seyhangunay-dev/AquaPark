import 'package:flutter/material.dart';
import '../../service_locator.dart';
import '../services/connectivity_service.dart';
import 'package:easy_localization/easy_localization.dart';

/// Sayfayı sarar, bağlantı yoksa üstte ince bir şerit gösterir
class ConnectionBanner extends StatelessWidget {
  final Widget child;

  const ConnectionBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final connectivityService = getIt<ConnectivityService>();

    return Column(
      children: [
        StreamBuilder<bool>(
          stream: connectivityService.connectionStream,
          initialData: connectivityService.isConnected,
          builder: (context, snapshot) {
            final connected = snapshot.data ?? true;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: connected ? 0 : 32,
              color: Colors.red.shade600,
              child: connected
                  ? null
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.wifi_off,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'No internet connection'.tr(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            );
          },
        ),
        Expanded(child: child),
      ],
    );
  }
}
