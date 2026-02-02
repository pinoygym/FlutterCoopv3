import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/data_providers.dart';

class SetPinScreen extends ConsumerStatefulWidget {
  const SetPinScreen({super.key});

  @override
  ConsumerState<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends ConsumerState<SetPinScreen> {
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirming = false;
  String? _error;

  void _onDigitPress(String digit) {
    setState(() {
      _error = null;
      if (!_isConfirming) {
        if (_pin.length < 6) _pin += digit;
        if (_pin.length == 6) {
          _isConfirming = true;
        }
      } else {
        if (_confirmPin.length < 6) _confirmPin += digit;
        if (_confirmPin.length == 6) _savePin();
      }
    });
  }

  void _onDelete() {
    setState(() {
      _error = null;
      if (!_isConfirming) {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      } else {
        if (_confirmPin.isNotEmpty) {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        } else {
          // Go back to first step and clear last digit to let user correct it?
          // Or reset confirmations?
          // Typical behavior: if confirming and delete, go back to last digit of first pin? No that's confusing.
          // If confirmPin is empty and delete pressed -> go back to entering first PIN?
          _isConfirming = false;
          _pin = '';
        }
      }
    });
  }

  Future<void> _savePin() async {
    if (_pin != _confirmPin) {
      setState(() {
        _error = "PINs do not match. Try again.";
        _pin = '';
        _confirmPin = '';
        _isConfirming = false;
      });
      return;
    }

    await ref.read(pinServiceProvider).savePin(_pin);
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Set Transaction PIN")),
      body: Column(
        children: [
          const SizedBox(height: 32),
          Text(
            _isConfirming ? "Confirm PIN" : "Create PIN",
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            _isConfirming ? "Re-enter your PIN" : "Enter a 6-digit PIN",
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 32),
          // Display dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (index) {
              final code = _isConfirming ? _confirmPin : _pin;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index < code.length
                      ? Theme.of(context).primaryColor
                      : Colors.grey[300],
                ),
              );
            }),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          const Spacer(),
          // Keypad
          ..._buildKeypad(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  List<Widget> _buildKeypad() {
    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [_key('1'), _key('2'), _key('3')],
      ),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [_key('4'), _key('5'), _key('6')],
      ),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [_key('7'), _key('8'), _key('9')],
      ),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [const SizedBox(width: 80), _key('0'), _backspaceKey()],
      ),
    ];
  }

  Widget _key(String label) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      width: 70,
      height: 70,
      child: OutlinedButton(
        onPressed: () => _onDigitPress(label),
        style: OutlinedButton.styleFrom(
          shape: const CircleBorder(),
          side: BorderSide(color: Colors.grey[200]!),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _backspaceKey() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      width: 70,
      height: 70,
      child: IconButton(
        onPressed: _onDelete,
        icon: const Icon(Icons.backspace_outlined),
      ),
    );
  }
}
