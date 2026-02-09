import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PasteableTextField extends StatefulWidget {
  final String? label;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final void Function(String?)? onSaved;
  final bool obscureText;
  final TextInputType? keyboardType;
  final bool enabled;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final bool enableSuggestions;
  final bool autocorrect;
  final bool enableInteractiveSelection;

  const PasteableTextField({
    super.key,
    this.label,
    this.controller,
    this.validator,
    this.onSaved,
    this.obscureText = false,
    this.keyboardType,
    this.enabled = true,
    this.autofocus = false,
    this.textInputAction,
    this.enableSuggestions = true,
    this.autocorrect = true,
    this.enableInteractiveSelection = true,
  });

  @override
  State<PasteableTextField> createState() => _PasteableTextFieldState();
}

class _PasteableTextFieldState extends State<PasteableTextField> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      onSaved: widget.onSaved,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      enableSuggestions: widget.enableSuggestions,
      autocorrect: widget.autocorrect,
      enableInteractiveSelection: widget.enableInteractiveSelection,
      decoration: InputDecoration(
        labelText: widget.label,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: const Icon(Icons.paste),
          onPressed: () async {
            final ClipboardData? data = await Clipboard.getData(
              Clipboard.kTextPlain,
            );
            if (data?.text != null && widget.controller != null) {
              widget.controller!.text = data!.text!;
              // Mover el cursor al final del texto
              widget.controller!.selection = TextSelection.fromPosition(
                TextPosition(offset: widget.controller!.text.length),
              );

              // Mostrar mensaje de confirmación
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Texto pegado: ${data.text}'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              }
            }
          },
          tooltip: 'Pegar texto (Ctrl+V)',
        ),
      ),
      // Manejar atajos de teclado
      onTap: () {
        // Seleccionar todo el texto al hacer tap
        if (widget.controller != null && widget.controller!.text.isNotEmpty) {
          widget.controller!.selection = TextSelection(
            baseOffset: 0,
            extentOffset: widget.controller!.text.length,
          );
        }
      },
    );
  }
}
