import 'package:extranet_app/app/di/app_dependencies.dart';
import 'package:extranet_app/app/responsive/device_type.dart';
import 'package:extranet_app/app/responsive/responsive_builder.dart';
import 'package:extranet_app/app/theme/app_colors.dart';
import 'package:extranet_app/features/login/presentation/bloc/bloc/login_bloc.dart';
import 'package:extranet_app/features/login/presentation/view/layouts/login_mobile_layout.dart';
import 'package:extranet_app/features/login/presentation/view/layouts/login_tablet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          LoginBloc(loginUseCase: AppDependencies.loginUseCase),
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        body: SafeArea(
          child: ResponsiveBuilder(
            builder: (context, deviceType) {
              if (deviceType == DeviceType.mobile) {
                return const LoginMobileLayout();
              }
              return const LoginTabletLayout();
            },
          ),
        ),
      ),
    );
  }
}
