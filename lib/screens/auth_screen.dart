import 'package:material_ui/material_ui.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Авторизация')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Экран авторизации пока в разработке',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
