import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/online_status_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class AppBaseScaffold extends StatelessWidget {
  final String title;
  final Widget body;

  const AppBaseScaffold({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          // We use StreamBuilder to listen to internest changes globally
          StreamBuilder<InternetStatus>(
            stream: InternetConnection().onStatusChange,
            builder: (context, snapshot) {
              bool connected = snapshot.data == InternetStatus.connected;
              return Padding(
                padding: const EdgeInsets.only(right: 20.0),
                child: Row(
                  children: [
                    Text(connected ? "Online " : "Offline ", 
                         style: const TextStyle(fontSize: 12)),
                    PulsingStatusDot(isConnected: connected),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: body,
    );
  }
}