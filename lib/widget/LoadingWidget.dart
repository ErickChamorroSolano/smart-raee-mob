import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

/// Widget reutilizable para mostrar indicadores de carga
class LoadingWidget extends StatelessWidget {
  final String? message;
  final Color? color;
  final double? size;
  final bool useSpinKit;

  const LoadingWidget({
    super.key,
    this.message,
    this.color,
    this.size,
    this.useSpinKit = true,
  });

  /// Widget de carga simple con CircularProgressIndicator
  static Widget simple({String? message, Color? color, double? size}) {
    return LoadingWidget(
      message: message,
      color: color,
      size: size,
      useSpinKit: false,
    );
  }

  /// Widget de carga con SpinKit
  static Widget withSpinKit({String? message, Color? color, double? size}) {
    return LoadingWidget(
      message: message,
      color: color,
      size: size,
      useSpinKit: true,
    );
  }

  /// Widget de carga centrado en pantalla completa
  static Widget fullScreen({
    String? message,
    Color? color,
    double? size,
    bool useSpinKit = true,
  }) {
    return Scaffold(
      body: Center(
        child: LoadingWidget(
          message: message,
          color: color,
          size: size,
          useSpinKit: useSpinKit,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = color ?? Theme.of(context).primaryColor;
    final spinnerSize = size ?? 30.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (useSpinKit)
          SpinKitThreeBounce(color: themeColor, size: spinnerSize)
        else
          SizedBox(
            width: spinnerSize,
            height: spinnerSize,
            child: CircularProgressIndicator(color: themeColor, strokeWidth: 2),
          ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
