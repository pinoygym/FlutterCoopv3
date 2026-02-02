import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/data_providers.dart';

class PinVerificationSheet extends ConsumerStatefulWidget {
  final VoidCallback onSuccess;
  final bool enableBiometrics;

  const PinVerificationSheet({
    super.key,
    required this.onSuccess,
    this.enableBiometrics = true,
  });

  @override
  ConsumerState<PinVerificationSheet> createState() =>
      _PinVerificationSheetState();
}

class _PinVerificationSheetState extends ConsumerState<PinVerificationSheet> {
  String _pin = '';
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.enableBiometrics) {
      _checkBiometrics();
    }
  }

  Future<void> _checkBiometrics() async {
    final biometricService = ref.read(biometricServiceProvider);
    final isSupported = await biometricService.isDeviceSupported();
    if (isSupported) {
      _authenticateBiometric();
    }
  }

  Future<void> _authenticateBiometric() async {
    setState(() => _isLoading = true);
    final biometricService = ref.read(biometricServiceProvider);
    final authenticated = await biometricService.authenticate(
      localizedReason: 'Authenticate to approve transaction',
    );

    if (authenticated) {
      widget.onSuccess();
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyPin() async {
    if (_pin.length != 6) return;

    setState(() => _isLoading = true);
    // Simulate delay
    await Future.delayed(const Duration(milliseconds: 300));

    final pinService = ref.read(pinServiceProvider);
    final isValid = await pinService.verifyPin(_pin);

    if (mounted) {
      setState(() => _isLoading = false);
      if (isValid) {
        widget.onSuccess();
      } else {
        setState(() {
          _error = 'Incorrect PIN';
          _pin = '';
        });
      }
    }
  }

  void _onDigitPress(String digit) {
    if (_pin.length < 6) {
      setState(() {
        _pin += digit;
        _error = null;
      });
      if (_pin.length == 6) {
        _verifyPin();
      }
    }
  }

  void _onDelete() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        _error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Enter PIN',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Enter your 6-digit PIN to confirm',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          // PIN Dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index < _pin.length
                      ? Theme.of(context).primaryColor
                      : Colors.grey[300],
                ),
              );
            }),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 32),
          // Keypad
          ..._buildKeypad(),
          const SizedBox(height: 24),
          if (widget.enableBiometrics)
            TextButton.icon(
              onPressed: _authenticateBiometric,
              icon: const Icon(Icons.fingerprint, size: 32),
              label: const Text('Use Biometrics'),
            ),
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
        key: Key('key_$label'),
        onPressed: _isLoading ? null : () => _onDigitPress(label),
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
        onPressed: _isLoading ? null : _onDelete,
        icon: const Icon(Icons.backspace_outlined),
      ),
    );
  }
}
