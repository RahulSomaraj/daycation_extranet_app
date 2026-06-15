import 'package:extranet_app/app/common/widgets/app_button.dart';
import 'package:extranet_app/app/router/app_routes.dart';
import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:extranet_app/app/theme/app_text_styles.dart';
import 'package:extranet_app/features/login/presentation/bloc/bloc/login_bloc.dart';
import 'package:extranet_app/features/login/presentation/bloc/bloc/login_event.dart';
import 'package:extranet_app/features/login/presentation/bloc/bloc/login_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Shared login UI: title, subtitle, username, password, primary button.
class LoginFormContent extends StatefulWidget {
  const LoginFormContent({super.key, required this.isTablet});

  final bool isTablet;

  @override
  State<LoginFormContent> createState() => _LoginFormContentState();
}

class _LoginFormContentState extends State<LoginFormContent> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  static const _loginCyan = Color(0xFF13C2D2);

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed(BuildContext context) {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Enter username and password')),
      );
      return;
    }

    context.read<LoginBloc>().add(
      LoginSubmitted(username: username, password: password),
    );
  }

  InputDecoration _boxedFieldDecoration({
    required double verticalPadding,
    required double radius,
  }) {
    const borderColor = Color(0xFFCCCCCC);
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: verticalPadding,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: _loginCyan, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.isTablet;
    final titleToSubtitle = t ? 12.0 : 10.0;
    final subtitleToFields = t ? 36.0 : 32.0;
    final fieldGap = t ? 24.0 : 20.0;
    final beforeButtonGap = t ? 40.0 : 36.0;
    final buttonHeight = t ? 56.0 : 52.0;
    final fieldRadius = t ? 12.0 : 10.0;
    final fieldVerticalPadding = t ? 16.0 : 14.0;

    final titleStyle = t
        ? AppTextStyles.loginTitleTablet
        : AppTextStyles.loginTitleMobile;
    final subtitleStyle = t
        ? AppTextStyles.loginSubtitleTablet
        : AppTextStyles.loginSubtitleMobile;
    final labelStyle = t
        ? AppTextStyles.loginFieldLabelTablet
        : AppTextStyles.loginFieldLabelMobile;
    final fieldInputStyle = t
        ? AppTextStyles.loginFieldInputTablet
        : AppTextStyles.loginFieldInputMobile;
    final buttonTextStyle = t
        ? AppTextStyles.loginButtonTextTablet
        : AppTextStyles.loginButtonTextMobile;

    final fieldDecoration = _boxedFieldDecoration(
      verticalPadding: fieldVerticalPadding,
      radius: fieldRadius,
    );

    return BlocConsumer<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          if (!context.mounted) return;
          context.go(AppRoutes.qrScan);
        }
        if (state is LoginSubmitFailed) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final loading = state is LoginLoading;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Log in', style: titleStyle),
            SizedBox(height: titleToSubtitle),
            Text(
              'Enter your account details to get started',
              style: subtitleStyle,
            ),
            SizedBox(height: subtitleToFields),
            Text('Username', style: labelStyle),
            SizedBox(height: t ? 10 : 8),
            TextField(
              controller: _usernameController,
              keyboardType: TextInputType.text,
              autocorrect: false,
              enabled: !loading,
              style: fieldInputStyle,
              decoration: fieldDecoration,
            ),
            SizedBox(height: fieldGap),
            Text('Password', style: labelStyle),
            SizedBox(height: t ? 10 : 8),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              enabled: !loading,
              style: fieldInputStyle,
              decoration: fieldDecoration.copyWith(
                suffixIcon: IconButton(
                  onPressed: loading
                      ? null
                      : () => setState(() {
                          _obscurePassword = !_obscurePassword;
                        }),
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.bodyText,
                  ),
                ),
              ),
            ),
            SizedBox(height: beforeButtonGap),
            if (loading)
              SizedBox(
                height: buttonHeight,
                child: const Center(child: CircularProgressIndicator()),
              )
            else
              AppButton(
                label: 'Log in',
                height: buttonHeight,
                onPressed: () => _onLoginPressed(context),
                textStyle: buttonTextStyle,
                borderRadius: 999,
                backgroundColor: AppColors.primaryButton,
              ),
          ],
        );
      },
    );
  }
}
