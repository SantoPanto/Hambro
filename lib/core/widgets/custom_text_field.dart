import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

/// Spor salonunda hızlı veri girişi için tasarlanmış,
/// önceki idmandaki "ağırlık veya tekrar" verisini yüksek kontrastlı (>= 4.5:1)
/// silik metin (placeholder/hintText) olarak gösteren, en az 48 px dokunma yüksekliğine
/// ve erişilebilirlik etiketine sahip sayısal metin kutusu (Madde 7 & 8).
class SetNumericInputField extends StatefulWidget {
  final String value;
  final String placeholder;
  final String? semanticLabel;
  final bool isDecimal;
  final bool isCompleted;
  final TextInputAction textInputAction;
  final ValueChanged<String> onChanged;
  final Key? fieldKey;

  const SetNumericInputField({
    super.key,
    required this.value,
    required this.placeholder,
    this.semanticLabel,
    this.isDecimal = false,
    this.isCompleted = false,
    this.textInputAction = TextInputAction.next,
    required this.onChanged,
    this.fieldKey,
  });

  @override
  State<SetNumericInputField> createState() => _SetNumericInputFieldState();
}

class _SetNumericInputFieldState extends State<SetNumericInputField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant SetNumericInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: TextField(
          key: widget.fieldKey,
          controller: _controller,
          onChanged: widget.onChanged,
          textAlign: TextAlign.center,
          textInputAction: widget.textInputAction,
          keyboardType: TextInputType.numberWithOptions(
            decimal: widget.isDecimal,
          ),
          inputFormatters: [
            if (widget.isDecimal)
              FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d{0,2}'))
            else
              FilteringTextInputFormatter.digitsOnly,
          ],
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: widget.isCompleted
                ? AppColors.primary
                : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: widget.placeholder,
            hintStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPlaceholder,
            ),
            filled: true,
            fillColor: widget.isCompleted
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.surfaceVariant,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p8,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              borderSide: BorderSide(
                color: widget.isCompleted
                    ? AppColors.primary.withValues(alpha: 0.4)
                    : AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
