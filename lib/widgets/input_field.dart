import 'package:flutter/material.dart';

class LoveInputField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final void Function(String)? onChanged;

  const LoveInputField({
    super.key,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.onChanged,
  });

  @override
  State<LoveInputField> createState() => _LoveInputFieldState();
}

class _LoveInputFieldState extends State<LoveInputField>
    with SingleTickerProviderStateMixin {
  late bool _obscure;
  late AnimationController _focusCtrl;
  late Animation<double> _borderAnim;
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
    _focusCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _borderAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _focusCtrl, curve: Curves.easeInOut));
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
      _isFocused ? _focusCtrl.forward() : _focusCtrl.reverse();
    });
  }

  @override
  void dispose() {
    _focusCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label,
            style: const TextStyle(fontFamily: 'Georgia', fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF2D2D2D))),
        const SizedBox(height: 10),
        AnimatedBuilder(
          animation: _borderAnim,
          builder: (_, child) => Container(
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFF2EDEB),
              borderRadius: BorderRadius.circular(50),
              border: Border.all(
                color: Color.lerp(Colors.transparent, const Color(0xFFB5294E), _borderAnim.value)!,
                width: 1.8,
              ),
              boxShadow: _isFocused
                  ? [BoxShadow(color: const Color(0xFFB5294E).withOpacity(0.12), blurRadius: 12, offset: const Offset(0, 4))]
                  : [],
            ),
            child: child,
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: _obscure,
            keyboardType: widget.keyboardType,
            onChanged: widget.onChanged,
            style: const TextStyle(fontSize: 15, color: Color(0xFF2D2D2D), fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: TextStyle(fontSize: 15, color: const Color(0xFF2D2D2D).withOpacity(0.35)),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 20, right: 12),
                child: Icon(widget.prefixIcon, size: 20,
                    color: _isFocused ? const Color(0xFFB5294E) : const Color(0xFF9E9E9E)),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              suffixIcon: widget.obscureText
                  ? GestureDetector(
                      onTap: () => setState(() => _obscure = !_obscure),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            size: 20, color: const Color(0xFF9E9E9E)),
                      ),
                    )
                  : null,
              suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 18),
            ),
          ),
        ),
      ],
    );
  }
}