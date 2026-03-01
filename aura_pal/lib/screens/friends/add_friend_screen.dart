import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../providers/providers.dart';
import '../../services/services.dart';

class AddFriendScreen extends ConsumerStatefulWidget {
  const AddFriendScreen({super.key});

  @override
  ConsumerState<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends ConsumerState<AddFriendScreen> {
  final _codeController = TextEditingController();
  bool _showScanner = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Friend')),
      body: _showScanner ? _buildScanner(theme) : _buildCodeEntry(theme),
    );
  }

  Widget _buildCodeEntry(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Enter Invite Code',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'Invite Code',
              hintText: 'e.g. ABC123',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.code),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _addByCode,
            child: const Text('Add Friend'),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => setState(() => _showScanner = true),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scan QR Code'),
          ),
        ],
      ),
    );
  }

  Widget _buildScanner(ThemeData theme) {
    return Column(
      children: [
        Expanded(
          child: MobileScanner(
            onDetect: (capture) {
              final barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                final code = barcode.rawValue;
                if (code != null) {
                  final engine = ref.read(friendEngineProvider);
                  final parsed = engine.parseInviteCode(code);
                  if (parsed != null) {
                    _addFriend(parsed);
                    return;
                  }
                }
              }
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton(
            onPressed: () => setState(() => _showScanner = false),
            child: const Text('Enter Code Manually'),
          ),
        ),
      ],
    );
  }

  void _addByCode() {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    final engine = ref.read(friendEngineProvider);
    if (!engine.isValidInviteCode(code)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid code format. Must be 6 characters.')),
      );
      return;
    }

    _addFriend(code);
  }

  Future<void> _addFriend(String code) async {
    await ref.read(friendsProvider.notifier).addFriendByCode(code);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Friend added with code $code!')),
      );
      Navigator.pop(context);
    }
  }
}
