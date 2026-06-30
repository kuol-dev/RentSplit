import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class EventLogger extends ChangeNotifier {
  final List<String> _events = [];

  List<String> get events => List.unmodifiable(_events.reversed);

  void log(String message) {
    final ts = DateTime.now().toIso8601String();
    _events.add('[$ts] $message');
    notifyListeners();
    // Also print to console for development inspection
    // ignore: avoid_print
    print('EventLogger: $message');
  }

  void clear() {
    _events.clear();
    notifyListeners();
  }
}

class KeyboardHandler extends StatefulWidget {
  final EventLogger logger;

  const KeyboardHandler({super.key, required this.logger});

  @override
  State<KeyboardHandler> createState() => _KeyboardHandlerState();
}

class _KeyboardHandlerState extends State<KeyboardHandler> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Autofocus so that keyboard events can be captured when screen appears.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKey(KeyEvent event) {
    if (event is KeyDownEvent) {
      final keyLabel = event.logicalKey.debugName ?? event.logicalKey.keyLabel;
      widget.logger.log('Key down: $keyLabel');
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: _handleKey,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text('Type on your keyboard — events will be logged.'),
      ),
    );
  }
}

class GestureLogger extends StatelessWidget {
  final EventLogger logger;

  const GestureLogger({super.key, required this.logger});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => logger.log('Tap detected'),
      onDoubleTap: () => logger.log('Double tap detected'),
      onLongPress: () => logger.log('Long press detected'),
      onPanStart: (_) => logger.log('Pan started'),
      onPanUpdate: (details) => logger.log(
        'Pan update: dx=${details.delta.dx}, dy=${details.delta.dy}',
      ),
      onPanEnd: (_) => logger.log('Pan ended'),
      child: Container(
        height: 180,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withAlpha(76),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.touch_app, size: 40),
            SizedBox(height: 8),
            Text('Touch / drag here'),
          ],
        ),
      ),
    );
  }
}

class InteractionScreen extends StatelessWidget {
  const InteractionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<EventLogger>(
      create: (_) => EventLogger(),
      child: const _InteractionScreenBody(),
    );
  }
}

class _InteractionScreenBody extends StatelessWidget {
  const _InteractionScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    final logger = Provider.of<EventLogger>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interaction Demo'),
        actions: [
          IconButton(
            onPressed: () =>
                Provider.of<EventLogger>(context, listen: false).clear(),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear logs',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureLogger(logger: logger),
            const SizedBox(height: 12),
            KeyboardHandler(logger: logger),
            const SizedBox(height: 12),
            const Text(
              'Event log',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Consumer<EventLogger>(
                builder: (context, log, _) {
                  final events = log.events;
                  if (events.isEmpty) {
                    return const Center(child: Text('No events yet'));
                  }
                  return ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index) => ListTile(
                      dense: true,
                      title: Text(
                        events[index],
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
