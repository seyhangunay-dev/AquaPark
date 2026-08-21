import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../../service_locator.dart';
import '../../core/services/connectivity_service.dart';
import '../../core/widgets/connection_banner.dart';
import 'login_provider.dart';
import 'package:rxdart/rxdart.dart';
import '../home/home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final idController = TextEditingController(text: '25861');
  final usernameController = TextEditingController(text: 'seyhan');
  final passwordController = TextEditingController(text: 'Seyhan123.');

  late final LoginProvider _provider = getIt<LoginProvider>();
  final connectivityService = getIt<ConnectivityService>();

  final _obscure$ = BehaviorSubject<bool>.seeded(true);

  StreamSubscription<void>? _successSub;

  @override
  void initState() {
    super.initState();
    _successSub = _provider.loginSuccess$.listen((_) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
      }
    });
  }

  @override
  void dispose() {
    _successSub?.cancel();
    idController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    _obscure$.close();
    super.dispose();
  }

  // Etiket (beyaz, kutunun üstünde) + TextField birlikte
  Widget _field({
    required String label,
    required TextEditingController controller,
    String? errorText,
    bool obscure = false,
    bool numberOnly = false,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: numberOnly ? TextInputType.number : TextInputType.text,
          inputFormatters: numberOnly
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            isDense: true,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.cyan, width: 2),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 4),
            child: Text(
              errorText,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ConnectionBanner(
        // sarmalayıcı
        child: Stack(
          children: [
            SizedBox.expand(
              child: Image.asset(
                'assets/images/loginbackground.jpg',
                fit: BoxFit.cover,
              ),
            ),

            Center(
              child: SingleChildScrollView(
                child: StreamBuilder<LoginState>(
                  stream: _provider.state$,
                  initialData: LoginState(),
                  builder: (context, snapshot) {
                    final state = snapshot.data ?? LoginState();
                    return Container(
                      margin: const EdgeInsets.all(20),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Sign In'.tr(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _field(
                            label: 'Tenant Id'.tr(),
                            controller: idController,
                            errorText: state.idError,
                            numberOnly: true,
                          ),
                          const SizedBox(height: 12),
                          _field(
                            label: 'Username'.tr(),
                            controller: usernameController,
                            errorText: state.usernameError,
                          ),
                          const SizedBox(height: 12),
                          StreamBuilder<bool>(
                            stream: _obscure$,
                            initialData: true,
                            builder: (context, snapshot) {
                              final obscure = snapshot.data ?? true;
                              return _field(
                                label: 'Password'.tr(),
                                controller: passwordController,
                                errorText: state.passwordError,
                                obscure: obscure,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    obscure
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () => _obscure$.add(!obscure),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: state.isLoading
                                ? null
                                : () => _provider.login(
                                    idController.text,
                                    usernameController.text,
                                    passwordController.text,
                                  ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.cyan,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: state.isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'Sign In'.tr(),
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                          if (state.message.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 16),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: state.isSuccess
                                    ? Colors.green.shade900.withOpacity(0.5)
                                    : Colors.red.shade900.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: state.isSuccess
                                      ? Colors.green.shade400
                                      : Colors.red.shade400,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    state.isSuccess
                                        ? Icons.check_circle_outline
                                        : Icons.error_outline,
                                    color: state.isSuccess
                                        ? Colors.greenAccent
                                        : Colors.redAccent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      state.message,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
