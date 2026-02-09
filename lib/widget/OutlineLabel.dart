import 'package:flutter/material.dart';

class OutlineLabel extends StatelessWidget {
  final String? textLabel;
  final Widget child;
  final double? padding;
  final Color? backgroundColor;

  const OutlineLabel({
    super.key,
    this.textLabel,
    required this.child,
    this.padding,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget retValue = SizedBox(
      // Altura mínima para evitar colapso de Stack
      height: 56,
      child: Stack(
        children: <Widget>[
          Positioned(
            right: 1,
            bottom: 0,
            left: 1,
            top: 5,
            child: Container(
              decoration: BoxDecoration(
                // Eliminar el borde para que no se muestre ningún borde negro
                // border: Border.all(
                //   color:
                //       Theme.of(context).textTheme.bodyLarge?.color ??
                //       Colors.black,
                // ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              child: child,
            ),
          ),
          Positioned(
            left: 5,
            top: 0,
            child: Container(
              decoration: BoxDecoration(color: Colors.white),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              child: textLabel != null
                  ? Text(
                      textLabel!,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
    if (((padding ?? 0.0) > 0.0) || backgroundColor != null) {
      return Container(
        margin: padding != null ? EdgeInsets.all(padding! / 2) : null,
        padding: padding != null ? EdgeInsets.all(padding! / 2) : null,
        color: backgroundColor,
        child: retValue,
      );
    } else {
      return retValue;
    }
  }
}
