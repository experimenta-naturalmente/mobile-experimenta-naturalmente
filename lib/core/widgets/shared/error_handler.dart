import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:turismo_rural_frontend/config/navigation_cubit.dart';
import 'package:turismo_rural_frontend/core/utils/enums.dart';

String describeError(String? error) {
  if (error == null || error.trim().isEmpty) {
    return 'Algo deu errado!';
  }

  var text = error.trim();
  if (text.startsWith('Exception: ')) {
    text = text.substring('Exception: '.length).trim();
  }

  final lower = text.toLowerCase();
  if (_isApiAccessError(lower) && !lower.startsWith('sem acesso')) {
    return 'Sem acesso à API.\n$text';
  }
  if (_isDatabaseError(lower) && !lower.startsWith('erro de banco')) {
    return 'Erro de banco de dados.\n$text';
  }
  return text;
}

bool _isApiAccessError(String lower) {
  return lower.contains('failed host lookup') ||
      lower.contains('socketexception') ||
      lower.contains('clientexception') ||
      lower.contains('connection refused') ||
      lower.contains('connection reset') ||
      lower.contains('connection timed out') ||
      lower.contains('network is unreachable') ||
      lower.contains('sem conexão') ||
      lower.contains('handshakeexception') ||
      lower.contains('failed to fetch');
}

bool _isDatabaseError(String lower) {
  return lower.contains('firestore') ||
      lower.contains('firebase_admin') ||
      lower.contains('banco de dados') ||
      lower.contains('database');
}

class ErrorHandler extends StatelessWidget {
  final String? error;
  final VoidCallback? onRetry;

  const ErrorHandler({
    super.key,
    this.error,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: Theme.of(context).textTheme.displaySmall!.color,
                  size: 60,
                ),
                const SizedBox(height: 24),
                Text(
                  'Oh não...',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ],
            ),
            const SizedBox(height: 24),
            SelectableText(
              describeError(error),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                if (onRetry != null) {
                  onRetry!();
                } else {
                  context
                      .read<NavigationCubit>()
                      .navigateTo(appPage: AppPage.home);
                }
              },
              child: const Text('Continuar'),
            ),
          ],
        ),
      ),
    );
  }
}
