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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Leave',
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
            onSelected: (value) {
              switch (value) {
                case 0:
                  // Screen share
                  break;
                case 1:
                  // Participants
                  break;
                case 2:
                  // Chat
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 0,
                child: Row(
                  children: [
                    Icon(Icons.screen_share),
                    SizedBox(width: 12),
                    Text('Screen share'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 1,
                child: Row(
                  children: [
                    Icon(Icons.people),
                    SizedBox(width: 12),
                    Text('Participants'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 2,
                child: Row(
                  children: [
                    Icon(Icons.chat),
                    SizedBox(width: 12),
                    Text('Open Chats'),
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
              child: Column(
                children: [
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      p['initials']!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          p['name']!,
                          style: Theme.of(context).textTheme.bodyLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // ---- PopupMenu for each participant ----
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, color: Colors.grey),
                        tooltip: 'More options',
                        onSelected: (action) {
                          if (action == 'message') {
                            // TODO: open private chat
                          } else if (action == 'mute') {
                            // TODO: mute participant
                          }
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'message',
                            child: Row(
                              children: [
                                Icon(Icons.message),
                                SizedBox(width: 12),
                                Text('Message'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'mute',
                            child: Row(
                              children: const [
                                Icon(Icons.volume_off),
                                SizedBox(width: 12),
                                Text(
                                  'Mute',
                                ), // name is appended dynamically below
                              ],
                            ),
                          ),
                        ],
                        // Dynamically change the mute label to include the name
                        // (PopupMenuButton doesn't support per-item text changes,
                        // so we rebuild the items inside onSelected if needed)
                        // For simplicity we keep it generic; you can pass the name
                        // via a closure if you need the exact name in the label.
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: _bottomBar(context),
    );
  }

  Widget _bottomBar(BuildContext context) {
    return BottomAppBar(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(_isMuted ? Icons.mic_off : Icons.mic),
            color: _isMuted ? Colors.red : null,
            tooltip: _isMuted ? 'Unmute' : 'Mute',
            onPressed: () => setState(() => _isMuted = !_isMuted),
          ),
          IconButton(
            icon: Icon(_isVideoOn ? Icons.videocam : Icons.videocam_off),
            color: _isVideoOn ? null : Colors.red,
            tooltip: _isVideoOn ? 'Turn off video' : 'Turn on video',
            onPressed: () => setState(() => _isVideoOn = !_isVideoOn),
          ),
          IconButton(
            icon: Icon(
              Icons.pan_tool,
              color: _isHandRaised ? Colors.blue : null,
            ),
            tooltip: _isHandRaised ? 'Lower hand' : 'Raise hand',
            onPressed: () => setState(() => _isHandRaised = !_isHandRaised),
          ),
          IconButton(
            icon: const Icon(Icons.call_end, color: Colors.white),
            color: Colors.pink,
            tooltip: 'Leave meeting',
            onPressed: () => context.go(AppPath.home),
          ),
        ],
      ),
    );
  }

  /// Shows the same popup when the tile is long-pressed.
  void _showParticipantPopup(BuildContext ctx, String name) {
    showMenu<String>(
      context: ctx,
      position: RelativeRect.fromLTRB(100, 100, 100, 100), // adjust as needed
      items: [
        const PopupMenuItem(
          value: 'message',
          child: Row(
            children: [
              Icon(Icons.message),
              SizedBox(width: 12),
              Text('Message'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'mute',
          child: Row(
            children: [
              const Icon(Icons.volume_off),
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
