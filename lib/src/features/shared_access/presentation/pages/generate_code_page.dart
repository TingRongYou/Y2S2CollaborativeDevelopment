import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/shared_access/shared_access_bloc.dart';
import '../bloc/shared_access/shared_access_event.dart';
import '../bloc/shared_access/shared_access_state.dart';
import '../widgets/invitation_code_card.dart';

class GenerateCodePage extends StatefulWidget {
  final String elderlyUserId;

  const GenerateCodePage({super.key, required this.elderlyUserId});

  @override
  State<GenerateCodePage> createState() => _GenerateCodePageState();
}

class _GenerateCodePageState extends State<GenerateCodePage> {
  Timer? _timer;
  String? _code;
  DateTime? _expiresAt;
  Duration _remainingTime = Duration.zero;

  @override
  void initState() {
    super.initState();

    // ✅ LOAD ACTIVE CODE DIRECTLY (NOT VIA BLOC)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final repository = context.read<SharedAccessBloc>().repository;

      final result = await repository.getActiveInvitationCode(
        widget.elderlyUserId,
      );

      if (result == null) return;

      final expiresAt = result["expiresAt"] as DateTime;
      final diff = expiresAt.difference(DateTime.now());

      if (diff.isNegative) return;

      setState(() {
        _code = result["code"] as String;
        _expiresAt = expiresAt;
        _remainingTime = diff;
      });

      _startTimer();
    });
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_expiresAt == null) return;

      final diff = _expiresAt!.difference(DateTime.now());

      if (diff.isNegative) {
        _timer?.cancel();
        setState(() => _remainingTime = Duration.zero);
      } else {
        setState(() => _remainingTime = diff);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SharedAccessBloc, SharedAccessState>(
      listener: (context, state) {
        if (state is InvitationCodeGenerated) {
          final diff = state.expiresAt.difference(DateTime.now());
          if (diff.isNegative) return;

          setState(() {
            _code = state.code;
            _expiresAt = state.expiresAt;
            _remainingTime = diff;
          });

          _startTimer();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Add Trusted User")),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text(
                "Generate an invitation code to share access",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () {
                  context.read<SharedAccessBloc>().add(
                    GenerateCodeRequested(elderlyUserId: widget.elderlyUserId),
                  );
                },
                child: const Text("Generate Invitation Code"),
              ),

              const SizedBox(height: 32),

              if (_code != null && _remainingTime > Duration.zero) ...[
                InvitationCodeCard(code: _code!, remainingTime: _remainingTime),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _code!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Code copied")),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text("Copy"),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.share),
                      label: const Text("WhatsApp"),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
