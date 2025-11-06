import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class InMeetScreen extends StatefulWidget {
  const InMeetScreen({super.key});

  @override
  State<InMeetScreen> createState() => _InMeetScreenState();
}

class _InMeetScreenState extends State<InMeetScreen> {
  bool _isMuted = false;
  bool _isVideoOn = true;
  bool _isHandRaised = false;
  bool _isRecordingVisible = true;

  late Timer _blinkTimer;

  final List<Map<String, String>> _participants = [
    {'initials': 'Pasha', 'name': 'Paras Shenmare (You)'},
    {'initials': 'T1', 'name': 'Test 1'},
    {'initials': 'T2', 'name': 'Test 2'},
    {'initials': 'T3', 'name': 'Test 1'},
    {'initials': 'T4', 'name': 'Test 2'},
  ];

  @override
  void initState() {
    super.initState();
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 600), (_) {
      if (mounted) {
        setState(() => _isRecordingVisible = !_isRecordingVisible);
      }
    });
  }

  @override
  void dispose() {
    _blinkTimer.cancel();
    super.dispose();
  }

  Color _iconColor(bool active, {Color? activeColor}) {
    final theme = Theme.of(context);
    final baseColor = theme.iconTheme.color ?? theme.colorScheme.onSurface;
    if (!active && theme.brightness == Brightness.light) {
      return baseColor.withValues(alpha: 0.75);
    }
    return active ? (activeColor ?? theme.colorScheme.error) : baseColor;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
        title: Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedOpacity(
                opacity: _isRecordingVisible ? 1.0 : 0.3,
                duration: const Duration(milliseconds: 300),
                child: const Icon(
                  Icons.fiber_manual_record,
                  color: Colors.red,
                  size: 16,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('00:12:11', style: TextStyle(fontSize: 14)),
                    Text(
                      'Meeting ID: XYZ-53U-79Y',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share',
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: 'XYZ-53U-79Y'));
              showToast(
                context,
                "Copied",
                "Meeting ID copied",
                ToastificationType.info,
              );
            },
          ),
          PopupMenuButton<int>(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 0,
                child: Row(
                  children: [
                    Icon(
                      Icons.screen_share,
                      color: Theme.of(context).iconTheme.color,
                    ),
                    const SizedBox(width: 12),
                    const Text('Screen share'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 1,
                child: Row(
                  children: [
                    Icon(
                      Icons.people,
                      color: Theme.of(context).iconTheme.color,
                    ),
                    const SizedBox(width: 12),
                    const Text('Participants'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 2,
                child: Row(
                  children: [
                    Icon(Icons.chat, color: Theme.of(context).iconTheme.color),
                    const SizedBox(width: 12),
                    const Text('Open Chats'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8.0),
        itemCount: _participants.length,
        itemBuilder: (context, i) {
          final p = _participants[i];
          return GestureDetector(
            onLongPress: () => _showParticipantPopup(context, p['name']!),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[900] : Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Text(
                        p['initials']!,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black54 : Colors.white70,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          p['name']!,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_vert,
                          color: Theme.of(context).iconTheme.color?.withValues(
                            alpha: isDark ? 0.7 : 0.6,
                          ),
                        ),
                        tooltip: 'More options',
                        color: isDark ? Colors.grey[800] : Colors.grey[300],
                        onSelected: (action) {
                          if (action == 'message') {
                            // TODO: open private chat
                          } else if (action == 'mute') {
                            // TODO: mute participant
                          }
                        },
                        itemBuilder: (ctx) => [
                          PopupMenuItem(
                            value: 'message',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.message,
                                  color: Theme.of(ctx).iconTheme.color,
                                ),
                                const SizedBox(width: 12),
                                const Text('Message'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'mute',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.volume_off,
                                  color: Theme.of(ctx).iconTheme.color,
                                ),
                                const SizedBox(width: 12),
                                const Text('Mute'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: _bottomBar(context),
      ),
    );
  }

  Widget _bottomBar(BuildContext context) {
    final theme = Theme.of(context);

    return BottomAppBar(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(_isMuted ? Icons.mic_off : Icons.mic),
            color: _iconColor(_isMuted, activeColor: theme.colorScheme.error),
            tooltip: _isMuted ? 'Unmute' : 'Mute',
            onPressed: () => setState(() => _isMuted = !_isMuted),
          ),
          IconButton(
            icon: Icon(_isVideoOn ? Icons.videocam : Icons.videocam_off),
            color: _iconColor(
              !_isVideoOn,
              activeColor: theme.colorScheme.error,
            ),
            tooltip: _isVideoOn ? 'Turn off video' : 'Turn on video',
            onPressed: () => setState(() => _isVideoOn = !_isVideoOn),
          ),
          IconButton(
            icon: Icon(
              Icons.pan_tool,
              color: _isHandRaised ? Colors.blue : _iconColor(false),
            ),
            tooltip: _isHandRaised ? 'Lower hand' : 'Raise hand',
            onPressed: () => setState(() => _isHandRaised = !_isHandRaised),
          ),
          IconButton(
            icon: const Icon(Icons.call_end),
            style: IconButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(12),
            ),
            tooltip: 'Leave meeting',
            onPressed: () => context.go(AppPath.home),
          ),
        ],
      ),
    );
  }

  void _showParticipantPopup(BuildContext ctx, String name) {
    final theme = Theme.of(ctx);
    final isDark = theme.brightness == Brightness.dark;

    showMenu<String>(
      context: ctx,
      position: const RelativeRect.fromLTRB(100, 100, 100, 100),
      color: isDark ? Colors.grey[800] : Colors.grey[100],
      items: [
        PopupMenuItem(
          value: 'message',
          child: Row(
            children: [
              Icon(Icons.message, color: theme.iconTheme.color),
              const SizedBox(width: 12),
              const Text('Message'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'mute',
          child: Row(
            children: [
              Icon(Icons.volume_off, color: theme.iconTheme.color),
              const SizedBox(width: 12),
              Text('Mute $name'),
            ],
          ),
        ),
      ],
    ).then((action) {
      if (action == null) return;
      if (action == 'message') {
        // TODO: open private chat
      } else if (action == 'mute') {
        // TODO: mute participant
      }
    });
  }
}
