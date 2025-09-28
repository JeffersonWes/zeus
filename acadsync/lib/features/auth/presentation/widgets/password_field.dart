import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class PasswordField extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final bool showStrengthIndicator;
  final FocusNode? focusNode;

  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.validator,
    this.onChanged,
    this.showStrengthIndicator = false,
    this.focusNode,
  });

  @override
  ConsumerState<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends ConsumerState<PasswordField> {
  bool _obscureText = true;
  Map<String, bool> _passwordValidation = {};

  @override
  void initState() {
    super.initState();
    if (widget.showStrengthIndicator) {
      widget.controller.addListener(_validatePassword);
    }
  }

  @override
  void dispose() {
    if (widget.showStrengthIndicator) {
      widget.controller.removeListener(_validatePassword);
    }
    super.dispose();
  }

  void _validatePassword() {
    final authNotifier = ref.read(authProvider.notifier);
    setState(() {
      _passwordValidation =
          authNotifier.validatePassword(widget.controller.text);
    });
  }

  void _toggleObscureText() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          obscureText: _obscureText,
          validator: widget.validator,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureText ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: _toggleObscureText,
            ),
          ),
        ),

        // Password Strength Indicator
        if (widget.showStrengthIndicator &&
            widget.controller.text.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildPasswordStrengthIndicator(theme),
        ],
      ],
    );
  }

  Widget _buildPasswordStrengthIndicator(ThemeData theme) {
  final validCount = _passwordValidation.values.where((v) => v).length;
  final strength = _passwordValidation.isEmpty
      ? 0.0
      : validCount / _passwordValidation.length;

  Color strengthColor;
  String strengthText;

  if (strength < 0.3) {
    strengthColor = Colors.red;
    strengthText = 'Weak';
  } else if (strength < 0.7) {
    strengthColor = Colors.orange;
    strengthText = 'Medium';
  } else {
    strengthColor = Colors.green;
    strengthText = 'Strong';
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              tween: Tween<double>(
                begin: 0.0,
                end: strength,
              ),
              builder: (context, value, child) {
                return LinearProgressIndicator(
                  value: value,
                  backgroundColor:
                      theme.colorScheme.surfaceContainerHighest.withAlpha(76),
                  valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(8),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: theme.textTheme.bodySmall?.copyWith(
                  color: strengthColor,
                  fontWeight: FontWeight.w600,
                ) ??
                TextStyle(color: strengthColor),
            child: Text(strengthText),
          ),
        ],
      ),
      const SizedBox(height: 8),

      // Requirements List
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          _buildRequirement(
            'At least 8 characters',
            _passwordValidation['minLength'] ?? false,
            theme,
          ),
          _buildRequirement(
            'Uppercase letter',
            _passwordValidation['hasUppercase'] ?? false,
            theme,
          ),
          _buildRequirement(
            'Lowercase letter',
            _passwordValidation['hasLowercase'] ?? false,
            theme,
          ),
          _buildRequirement(
            'Number',
            _passwordValidation['hasDigits'] ?? false,
            theme,
          ),
          _buildRequirement(
            'Special character',
            _passwordValidation['hasSpecialChars'] ?? false,
            theme,
          ),
        ],
      ),
    ],
  );
}

  Widget _buildRequirement(String text, bool isValid, ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isValid ? Icons.check_circle : Icons.cancel,
          size: 16,
          color: isValid ? Colors.green : Colors.red,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isValid ? Colors.green : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
