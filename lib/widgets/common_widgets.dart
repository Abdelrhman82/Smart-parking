// Reusable widgets
// Student: ____________
import 'dart:async';

import 'package:flutter/material.dart';

/// Runs a database write and reports problems to the user
Future<void> runSave(BuildContext context, Future<void> write) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await write.timeout(const Duration(seconds: 8));
  } on TimeoutException {
    messenger.showSnackBar(
        const SnackBar(content: Text('Not confirmed yet. Check your internet.')));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Could not save: $e')));
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.children, this.online, this.onTap});

  final String title;
  final List<Widget> children;
  final bool? online; // shows the status chip when not null
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
                if (online != null)
                  Chip(
                    avatar: Icon(Icons.circle, size: 12, color: online! ? Colors.green : Colors.grey),
                    label: Text(online! ? 'Online' : 'Offline'),
                  ),
              ]),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class Reading extends StatelessWidget {
  const Reading({super.key, required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

class CommandSelector extends StatelessWidget {
  const CommandSelector(
      {super.key, required this.value, required this.options, required this.enabled, required this.onChanged});

  final String value;
  final List<String> options;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: [for (final o in options) ButtonSegment(value: o, label: Text(o))],
      selected: {options.contains(value) ? value : options.first},
      onSelectionChanged: enabled ? (selected) => onChanged(selected.first) : null,
    );
  }
}

/// Slider that saves when the user releases it
class ThresholdSlider extends StatefulWidget {
  const ThresholdSlider(
      {super.key,
      required this.label,
      required this.unit,
      required this.value,
      required this.min,
      required this.max,
      required this.divisions,
      required this.onSave});

  final String label;
  final String unit;
  final double value, min, max;
  final int divisions;
  final Future<void> Function(int value) onSave;

  @override
  State<ThresholdSlider> createState() => _ThresholdSliderState();
}

class _ThresholdSliderState extends State<ThresholdSlider> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final value = (_dragging ?? widget.value).clamp(widget.min, widget.max).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${widget.label}: ${value.round()} ${widget.unit}'),
        Slider(
          value: value,
          min: widget.min,
          max: widget.max,
          divisions: widget.divisions,
          onChanged: (v) => setState(() => _dragging = v),
          onChangeEnd: (v) async {
            await runSave(context, widget.onSave(v.round()));
            if (mounted) setState(() => _dragging = null);
          },
        ),
      ],
    );
  }
}

class AlertBanner extends StatelessWidget {
  const AlertBanner({super.key, required this.message, this.icon = Icons.warning_amber});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(children: [
        Icon(icon, color: colors.onErrorContainer),
        const SizedBox(width: 12),
        Expanded(child: Text(message, style: TextStyle(color: colors.onErrorContainer))),
      ]),
    );
  }
}

/// Used for empty and error states
class MessageView extends StatelessWidget {
  const MessageView({super.key, required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 56),
          const SizedBox(height: 16),
          Text(text, textAlign: TextAlign.center),
          if (onRetry != null) TextButton(onPressed: onRetry, child: const Text('Retry')),
        ]),
      ),
    );
  }
}
