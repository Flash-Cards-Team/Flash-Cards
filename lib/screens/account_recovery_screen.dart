import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../utils/validators.dart';

enum _RecoveryStep { email, code, newPassword }

class AccountRecoveryScreen extends StatefulWidget {
  const AccountRecoveryScreen({super.key});

  @override
  State<AccountRecoveryScreen> createState() => _AccountRecoveryScreenState();
}

class _AccountRecoveryScreenState extends State<AccountRecoveryScreen> {
  static const int _codeLength = 6;
  static const int _resendSeconds = 60;

  _RecoveryStep _step = _RecoveryStep.email;

  final _emailFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  // Один контроллер и фокус-узел на каждую ячейку кода.
  final List<TextEditingController> _codeControllers =
  List.generate(_codeLength, (_) => TextEditingController());
  final List<FocusNode> _codeFocusNodes =
  List.generate(_codeLength, (_) => FocusNode());

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  // Таймер повторной отправки.
  Timer? _resendTimer;
  int _resendLeft = 0;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    for (final c in _codeControllers) {
      c.dispose();
    }
    for (final f in _codeFocusNodes) {
      f.dispose();
    }
    _resendTimer?.cancel();
    super.dispose();
  }

  String get _codeValue => _codeControllers.map((c) => c.text).join();

  // ---------- Таймер повторной отправки ----------

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendLeft = _resendSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _resendLeft--;
        if (_resendLeft <= 0) {
          timer.cancel();
        }
      });
    });
  }

  // ---------- Действия по шагам ----------

  Future<void> _sendCode() async {
    if (!_emailFormKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _step = _RecoveryStep.code;
    });
    _startResendTimer();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Письмо с кодом отправлено на ${_emailController.text.trim()}',
        ),
      ),
    );

    // Фокус на первую ячейку кода.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _codeFocusNodes.first.requestFocus();
    });
  }

  Future<void> _resendCode() async {
    if (_resendLeft > 0 || _isLoading) return;

    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    setState(() => _isLoading = false);
    _startResendTimer();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Код отправлен повторно')),
    );
  }

  Future<void> _confirmCode() async {
    if (!_codeFormKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _step = _RecoveryStep.newPassword;
    });
  }

  Future<void> _savePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Пароль успешно изменён')),
    );

    Navigator.of(context).pop(true);
  }

  void _goBack() {
    switch (_step) {
      case _RecoveryStep.email:
        Navigator.of(context).pop();
        break;
      case _RecoveryStep.code:
        _resendTimer?.cancel();
        setState(() {
          _step = _RecoveryStep.email;
          _resendLeft = 0;
          for (final c in _codeControllers) {
            c.clear();
          }
        });
        break;
      case _RecoveryStep.newPassword:
        setState(() {
          _step = _RecoveryStep.code;
          _passwordController.clear();
          _confirmController.clear();
        });
        break;
    }
  }

  // ---------- Шапка: заголовки/подзаголовки/иконки ----------

  String get _title {
    switch (_step) {
      case _RecoveryStep.email:
        return 'Забыли пароль?';
      case _RecoveryStep.code:
        return 'Введите код';
      case _RecoveryStep.newPassword:
        return 'Новый пароль';
    }
  }

  String get _subtitle {
    switch (_step) {
      case _RecoveryStep.email:
        return 'Укажите e-mail, и мы отправим код для восстановления пароля';
      case _RecoveryStep.code:
        return 'Мы отправили 6-значный код на ${_emailController.text.trim()}';
      case _RecoveryStep.newPassword:
        return 'Придумайте новый пароль для входа в аккаунт';
    }
  }

  IconData get _icon {
    switch (_step) {
      case _RecoveryStep.email:
        return Icons.lock_outline_rounded; // ровная, симметричная иконка
      case _RecoveryStep.code:
        return Icons.mark_email_read_outlined;
      case _RecoveryStep.newPassword:
        return Icons.password_rounded;
    }
  }

  // ---------- Ввод кода: 6 ячеек с подчёркиванием ----------

  Widget _buildCodeField() {
    return Form(
      key: _codeFormKey,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_codeLength, _buildCodeCell),
              ),
              // Скрытый FormField — только для сообщения об ошибке.
              FormField<String>(
                validator: (_) {
                  final code = _codeValue;
                  if (code.isEmpty) return 'Введите код';
                  if (code.length != _codeLength) return 'Код из 6 цифр';
                  if (!RegExp(r'^\d{6}$').hasMatch(code)) {
                    return 'Только цифры';
                  }
                  return null;
                },
                builder: (state) {
                  if (state.hasError) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 10, left: 4),
                      child: Text(
                        state.errorText ?? '',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCodeCell(int index) {
    final colors = Theme.of(context).colorScheme;

    return Focus(
      // Перехватываем backspace на пустой ячейке (десктоп/веб).
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent || event is KeyRepeatEvent) {
          final isBackspace =
              event.logicalKey == LogicalKeyboardKey.backspace;
          if (isBackspace &&
              _codeControllers[index].text.isEmpty &&
              index > 0) {
            _codeControllers[index - 1].clear();
            _codeFocusNodes[index - 1].requestFocus();
            _codeFormKey.currentState?.validate();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: SizedBox(
        width: 40,
        child: TextFormField(
          controller: _codeControllers[index],
          focusNode: _codeFocusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          // Только цифры, максимум 1 символ.
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(1),
          ],
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: colors.onSurface,
          ),
          decoration: InputDecoration(
            counterText: '',
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colors.outline, width: 2),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colors.primary, width: 2),
            ),
            errorBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colors.error, width: 2),
            ),
          ),
          onChanged: (value) {
            // Вставка нескольких цифр — распределяем по ячейкам.
            if (value.length > 1) {
              final digits = value.replaceAll(RegExp(r'\D'), '');
              for (var i = 0; i < _codeLength; i++) {
                _codeControllers[i].text =
                i < digits.length ? digits[i] : '';
              }
              final lastIndex =
              (digits.length - 1).clamp(0, _codeLength - 1);
              _codeFocusNodes[lastIndex].requestFocus();
              _codeFormKey.currentState?.validate();
              return;
            }

            // Ввод цифры — вперёд.
            if (value.isNotEmpty && index < _codeLength - 1) {
              _codeFocusNodes[index + 1].requestFocus();
            }
            // Удаление в непустой ячейке (мобильный backspace) — назад.
            else if (value.isEmpty && index > 0) {
              _codeFocusNodes[index - 1].requestFocus();
            }

            _codeFormKey.currentState?.validate();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Восстановление аккаунта',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _goBack,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Шапка.
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Column(
                    children: [
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _icon,
                          color: AppColors.primary,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          _subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Шаг 1 — e-mail.
            if (_step == _RecoveryStep.email)
              Form(
                key: _emailFormKey,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    child: TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _sendCode(),
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: Validators.email,
                    ),
                  ),
                ),
              ),

            // Шаг 2 — код.
            if (_step == _RecoveryStep.code) _buildCodeField(),

            // Шаг 3 — новый пароль.
            if (_step == _RecoveryStep.newPassword)
              Form(
                key: _passwordFormKey,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Новый пароль',
                            prefixIcon:
                            const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(() =>
                                _obscurePassword = !_obscurePassword);
                              },
                            ),
                          ),
                          validator: Validators.password,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _confirmController,
                          obscureText: _obscureConfirm,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _savePassword(),
                          decoration: InputDecoration(
                            labelText: 'Повторите пароль',
                            prefixIcon:
                            const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(() =>
                                _obscureConfirm = !_obscureConfirm);
                              },
                            ),
                          ),
                          validator: (value) => Validators.confirmPassword(
                            value,
                            _passwordController.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 12),

            // Кнопка действия + повторная отправка.
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: _isLoading ? null : _onPrimaryAction,
                        child: _isLoading
                            ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                          ),
                        )
                            : Text(
                          _primaryActionLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (_step == _RecoveryStep.code) ...[
                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: (_resendLeft > 0 || _isLoading)
                            ? null
                            : _resendCode,
                        child: Text(
                          _resendLeft > 0
                              ? 'Отправить повторно через $_resendLeft с'
                              : 'Отправить код повторно',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  VoidCallback get _onPrimaryAction {
    switch (_step) {
      case _RecoveryStep.email:
        return _sendCode;
      case _RecoveryStep.code:
        return _confirmCode;
      case _RecoveryStep.newPassword:
        return _savePassword;
    }
  }

  String get _primaryActionLabel {
    switch (_step) {
      case _RecoveryStep.email:
        return 'Отправить код';
      case _RecoveryStep.code:
        return 'Подтвердить';
      case _RecoveryStep.newPassword:
        return 'Сохранить пароль';
    }
  }
}