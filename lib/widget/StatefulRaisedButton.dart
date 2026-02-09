import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class StatefulRaisedButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final double? elevation;
  final Color? color;

  const StatefulRaisedButton({
    super.key,
    required this.child,
    this.onPressed,
    this.elevation,
    this.color,
  });

  @override
  State<StatefulRaisedButton> createState() => _StatefulRaisedButtonState();
}

class _StatefulRaisedButtonState
    extends State<StatefulRaisedButton> /* with TickerProviderStateMixin*/ {
  bool loading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    loading = false;
    super.dispose();
  }

  void _onPressed() async {
    setState(() {
      print("setting to true");
      loading = true;
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      try {
        widget.onPressed!();
        Future.delayed(const Duration(milliseconds: 600), () {
          if (loading) {
            setState(() {
              print("setting to false");
              loading = false;
            });
          }
        });
      } catch (e) {
        setState(() {
          print("setting to false because $e");
          loading = false;
        });
      }
    });
  }

  Widget _buildChild() {
    return (loading
        ? SpinKitThreeBounce(color: Colors.white, size: 25)
        : widget.child);
  }

  @override
  Widget build(BuildContext context) {
    print("build with $loading");
    return GestureDetector(
      onTapDown: (details) => setState(() {
        loading = true;
      }),
      onTapUp: (details) => setState(() {
        loading = false;
      }),
      onTapCancel: () => setState(() {
        loading = false;
      }),
      child: ElevatedButton(
        onPressed: () => _onPressed(),
        style: ElevatedButton.styleFrom(
          elevation: loading
              ? (widget.elevation ?? 2.0) * 0.5
              : widget.elevation ?? 2.0,
          backgroundColor: widget.color,
        ),
        child: _buildChild(),
      ),
    );
  }
}
