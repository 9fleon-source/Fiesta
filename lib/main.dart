import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'widgets/by4k_header.dart';
import 'widgets/led_sign_mode.dart';
import 'widgets/party_rgb_mode.dart';
import 'widgets/strobe_mode.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  WakelockPlus.enable().catchError((_) {});
  runApp(const FiestaBy4kApp());
}

/// Minimalist party light, LED strobe, and LED marquee app by @by4k.app.
class FiestaBy4kApp extends StatelessWidget {
  const FiestaBy4kApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fiesta By4K.app',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0F),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

enum _AppMode { strobe, partyRgb, ledSign }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _AppMode _mode = _AppMode.strobe;

  Widget _buildActiveMode() {
    switch (_mode) {
      case _AppMode.strobe:
        return const StrobeMode();
      case _AppMode.partyRgb:
        return const PartyRgbMode();
      case _AppMode.ledSign:
        return const LedSignMode();
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 500;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(child: _buildActiveMode()),

          // Always-visible top-center @by4k.app logo
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: By4kHeader(),
          ),

          // Minimalist 3-button bottom mode selector
          Positioned(
            left: 12,
            right: 12,
            bottom: compact ? 8 : 18,
            child: SafeArea(
              top: false,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: EdgeInsets.all(compact ? 4 : 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ModeButton(
                          icon: Icons.flash_on_rounded,
                          label: 'Estrobo',
                          compact: compact,
                          selected: _mode == _AppMode.strobe,
                          onTap: () => setState(() => _mode = _AppMode.strobe),
                        ),
                        _ModeButton(
                          icon: Icons.palette_rounded,
                          label: 'Fiesta',
                          compact: compact,
                          selected: _mode == _AppMode.partyRgb,
                          onTap: () =>
                              setState(() => _mode = _AppMode.partyRgb),
                        ),
                        _ModeButton(
                          icon: Icons.text_fields_rounded,
                          label: 'Letrero',
                          compact: compact,
                          selected: _mode == _AppMode.ledSign,
                          onTap: () => setState(() => _mode = _AppMode.ledSign),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.icon,
    required this.label,
    required this.compact,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool compact;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 14 : 16,
          vertical: compact ? 7 : 10,
        ),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: compact ? 16 : 18,
              color: selected ? Colors.white : Colors.white54,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.white54,
                fontSize: compact ? 12 : 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
