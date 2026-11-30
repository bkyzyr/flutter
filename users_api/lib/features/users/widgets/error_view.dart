import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import 'message_view.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (error) {
      NoConnectionException() => MessageView(
        icon: Icons.wifi_off,
        title: 'No connection',
        text: 'Check your network and try again.',
        onRetry: onRetry,
      ),
      ServerException(:final status) => MessageView(
        icon: Icons.cloud_off,
        title: 'Server error $status',
        text: 'The server is having problems.',
        onRetry: onRetry,
      ),
      NotFoundException() || UnauthorizedException() => const MessageView(
        icon: Icons.search_off,
        title: 'Not found',
        text: 'The requested data was not found or access is denied.',
      ),
      BadResponseException() => const MessageView(
        icon: Icons.error_outline,
        title: 'Unreadable data',
        text: 'The server sent data the app could not read.',
      ),
    };
  }
}
