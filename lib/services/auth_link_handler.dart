import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/constants.dart';
import 'app_controller.dart';

class PasswordResetRouteArgs {
  const PasswordResetRouteArgs({
    required this.oobCode,
    this.email,
  });

  final String oobCode;
  final String? email;
}

class AuthLinkHandler {
  AuthLinkHandler._();

  static final AuthLinkHandler instance = AuthLinkHandler._();
  static const MethodChannel _channel = MethodChannel('sharehub/auth_links');

  bool _initialized = false;
  GlobalKey<NavigatorState>? _navigatorKey;

  Future<void> initialize(GlobalKey<NavigatorState> navigatorKey) async {
    if (_initialized) return;
    _navigatorKey = navigatorKey;
    _channel.setMethodCallHandler(_handleMethodCall);
    _initialized = true;
    String? initialLink;
    try {
      initialLink = await _channel.invokeMethod<String>('getInitialLink');
    } on MissingPluginException {
      initialLink = null;
    } on PlatformException {
      initialLink = null;
    }
    if (initialLink != null && initialLink.isNotEmpty) {
      unawaited(_routeIncomingLink(initialLink));
    }
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    if (call.method != 'onLinkReceived') return null;
    final rawLink = call.arguments as String?;
    if (rawLink == null || rawLink.isEmpty) return null;
    await _routeIncomingLink(rawLink);
    return null;
  }

  Future<void> _routeIncomingLink(String rawLink) async {
    final actionUri = _extractActionUri(Uri.tryParse(rawLink));
    if (actionUri == null) return;
    if (actionUri.queryParameters['mode'] != 'resetPassword') return;

    final code = actionUri.queryParameters['oobCode'];
    if (code == null || code.isEmpty) return;

    final email = actionUri.queryParameters['email'];
    if (email != null && email.trim().isNotEmpty) {
      await AppController.instance.markPasswordResetRequested(email);
    }

    final navigator = _navigatorKey?.currentState;
    if (navigator == null) return;

    navigator.pushNamedAndRemoveUntil(
      AppConstants.passwordReset,
      (route) => false,
      arguments: PasswordResetRouteArgs(
        oobCode: code,
        email: email,
      ),
    );
  }

  Uri? _extractActionUri(Uri? uri, {int depth = 0}) {
    if (uri == null || depth > 3) return uri;
    final nestedLink =
        uri.queryParameters['link'] ?? uri.queryParameters['continueUrl'];
    if (nestedLink == null || nestedLink.isEmpty) return uri;
    return _extractActionUri(
      Uri.tryParse(Uri.decodeComponent(nestedLink)),
      depth: depth + 1,
    );
  }
}
