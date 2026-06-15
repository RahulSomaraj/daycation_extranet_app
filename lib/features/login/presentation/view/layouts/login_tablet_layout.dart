import 'package:extranet_app/features/login/presentation/view/layouts/login_form_content.dart';
import 'package:flutter/material.dart';

class LoginTabletLayout extends StatelessWidget {
  const LoginTabletLayout({super.key});

  static const _maxFormWidth = 420.0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxFormWidth),
          child: const LoginFormContent(isTablet: true),
        ),
      ),
    );
  }
}
