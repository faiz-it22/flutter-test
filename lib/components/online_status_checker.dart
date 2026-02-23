import 'package:flutter/material.dart';


class PulsingStatusDot extends StatefulWidget {
  final bool isConnected;
  const PulsingStatusDot({super.key, required this.isConnected});

  @override
  State<PulsingStatusDot> createState() => _PulsingStatusDotState();
}

class _PulsingStatusDotState extends State<PulsingStatusDot> 
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true); // This creates the "breathing" loop
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color statusColor = widget.isConnected ? Colors.greenAccent : Colors.redAccent;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: statusColor,
            boxShadow: [
              BoxShadow(
                color: statusColor.withOpacity(0.6),
                // The glow expands and contracts based on animation value
                blurRadius: 4 + (_controller.value * 8),
                spreadRadius: _controller.value * 4,
              ),
            ],
          ),
        );
      },
    );
  }
}