import 'package:flutter/material.dart';

class DeviceTagField extends StatefulWidget {
  final String value;
  final String label;
  final String helper;
  final ValueChanged<String> onSubmitted;

  const DeviceTagField({
    super.key,
    required this.value,
    required this.label,
    required this.helper,
    required this.onSubmitted,
  });

  @override
  State<DeviceTagField> createState() => _DeviceTagFieldState();
}

class _DeviceTagFieldState extends State<DeviceTagField> {
  static const _maxLength = 64;

  late final TextEditingController _controller;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focus = FocusNode();
    _focus.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(DeviceTagField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focus,
      textInputAction: TextInputAction.done,
      maxLength: _maxLength,
      decoration: InputDecoration(labelText: widget.label, helperText: widget.helper, counterText: ''),
      onEditingComplete: () {
        _focus.unfocus();
      },
    );
  }

  void _onFocusChange() {
    if (_focus.hasFocus) {
      return;
    }
    final next = _controller.text;
    if (next == widget.value) {
      return;
    }
    widget.onSubmitted(next);
  }
}
