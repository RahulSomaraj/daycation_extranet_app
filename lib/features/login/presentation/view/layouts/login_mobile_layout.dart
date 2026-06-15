import 'package:extranet_app/features/login/presentation/view/layouts/login_form_content.dart';
import 'package:flutter/material.dart';

class LoginMobileLayout extends StatelessWidget {
  const LoginMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: LoginFormContent(isTablet: false),
    );
  }
}
