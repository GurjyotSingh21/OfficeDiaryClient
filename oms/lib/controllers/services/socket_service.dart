// import 'package:flutter/foundation.dart';
// import 'package:socket_io_client/socket_io_client.dart' as IO;

// /// Singleton Socket.IO Service
// /// Handles connection, real-time signaling, and meeting events.
// class SocketService {
//   static final SocketService _instance = SocketService._internal();
//   factory SocketService() => _instance;
//   SocketService._internal();

//   IO.Socket? _socket;
//   bool _isConnected = false;

//   bool get isConnected => _isConnected;
//   IO.Socket? get socket => _socket;

//   /// ✅ Connect to Socket.IO backend
//   void connect({
//     required String meetingId,
//     required String userId,
//     required String userName,
//   }) {
//     if (_socket != null && (_isConnected || _socket!.connected)) {
//       debugPrint('⚠️ Socket already connected — skipping new connection');
//       return;
//     }

//     try {
//       _socket = IO.io(
//         "https://omsshopcarddserver-production-3962.up.railway.app",
//         IO.OptionBuilder()
//             .setTransports(['websocket'])
//             .enableReconnection()
//             .setReconnectionAttempts(5)
//             .setReconnectionDelay(1000)
//             .disableAutoConnect()
//             .build(),
//       );

//       _socket!.connect();

//       _socket!.onConnect((_) {
//         _isConnected = true;
//         debugPrint('✅ Connected to Socket.IO server');
//         _emitJoinMeeting(meetingId, userId, userName);
//       });

//       _socket!.onDisconnect((_) {
//         _isConnected = false;
//         debugPrint('❌ Disconnected from Socket.IO server');
//       });

//       _socket!.onConnectError((err) {
//         debugPrint('⚠️ Connection error: $err');
//       });

//       _socket!.onError((err) {
//         debugPrint('⚠️ Socket error: $err');
//       });

//       // Core backend-supported listeners
//       _socket!.on("USER_JOINED", (data) {
//         debugPrint("👋 USER_JOINED: $data");
//       });

//       _socket!.on("disconnect", (_) {
//         debugPrint("🚪 Disconnect event received (user left)");
//       });
//     } catch (e) {
//       debugPrint('❌ Socket connection failed: $e');
//     }
//   }

//   // ============================================================
//   // 🔹 Event Emitters
//   // ============================================================

//   /// Emit JOIN_MEETING event (as per backend spec)
//   void _emitJoinMeeting(String meetingId, String userId, String userName) {
//     if (_socket == null || !_isConnected) {
//       debugPrint("⚠️ Cannot emit JOIN_MEETING — socket not connected");
//       return;
//     }

//     _socket!.emit("JOIN_MEETING", {
//       "meetingId": meetingId,
//       "userId": userId,
//       "userName": userName,
//     });
//     debugPrint("📡 JOIN_MEETING emitted for meeting $meetingId");
//   }

//   /// Optional generic emitter
//   void emit(String event, dynamic data) {
//     if (_socket == null || !_isConnected) return;
//     _socket!.emit(event, data);
//   }

//   // ============================================================
//   // 🔹 Listeners
//   // ============================================================

//   /// Listen to backend’s USER_JOINED event
//   void onUserJoined(Function(Map<String, dynamic>) callback) {
//     _socket?.on("USER_JOINED", (data) {
//       if (data != null) {
//         final map = Map<String, dynamic>.from(data);
//         debugPrint("👥 User joined event received: $map");
//         callback(map);
//       }
//     });
//   }

//   /// Listen for global disconnect
//   void onDisconnect(Function() callback) {
//     _socket?.on("disconnect", (_) {
//       debugPrint("🚪 User disconnected (disconnect event)");
//       callback();
//     });
//   }

//   // ============================================================
//   // 🔹 Lifecycle Helpers
//   // ============================================================

//   /// Clean disconnect
//   void disconnect() {
//     if (_socket != null) {
//       _socket!.disconnect();
//       _socket!.dispose();
//       _socket = null;
//       _isConnected = false;
//       debugPrint("🔌 Socket disconnected and disposed");
//     }
//   }

//   /// Manual reconnect
//   void reconnect() {
//     if (_socket == null) return;
//     _socket!.connect();
//     debugPrint("🔁 Attempting manual reconnection...");
//   }
// }

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

/// Singleton Socket.IO Service
/// Handles connection, real-time signaling, and meeting events.
class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;

  bool get isConnected => _isConnected;
  IO.Socket? get socket => _socket;

  // ============================================================
  // 🔹 CONNECT
  // ============================================================
  void connect({
    required String meetingId,
    required String userId,
    required String userName,
  }) {
    // Prevent multiple sockets
    if (_socket != null && (_isConnected || _socket!.connected)) {
      debugPrint('⚠️ Socket already connected — skipping new connection');
      return;
    }

    try {
      _socket = IO.io(
        "https://omsshopcarddserver-production-3962.up.railway.app",
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .enableReconnection()
            .setReconnectionAttempts(5)
            .setReconnectionDelay(1000)
            .disableAutoConnect()
            .build(),
      );

      _socket!.connect();

      _socket!.onConnect((_) {
        _isConnected = true;
        debugPrint('✅ Connected to Socket.IO server');
        emitJoinMeeting(meetingId, userId, userName);
      });

      _socket!.onDisconnect((_) {
        _isConnected = false;
        debugPrint('❌ Disconnected from Socket.IO server');
      });

      _socket!.onConnectError((err) {
        debugPrint('⚠️ Socket connection error: $err');
      });

      _socket!.onError((err) {
        debugPrint('⚠️ Socket general error: $err');
      });

      // Debug core events
      _socket!.on("USER_JOINED", (data) => debugPrint("👋 USER_JOINED: $data"));
      _socket!.on("USER_LEFT", (data) => debugPrint("🚪 USER_LEFT: $data"));
      _socket!.on(
        "EXISTING_PARTICIPANTS",
        (data) => debugPrint("👥 EXISTING_PARTICIPANTS: $data"),
      );
    } catch (e) {
      debugPrint('❌ Socket connection failed: $e');
    }
  }

  // ============================================================
  // 🔹 EMITTERS
  // ============================================================

  /// Automatically emits JOIN_MEETING when connected
  void emitJoinMeeting(String meetingId, String userId, String userName) {
    if (_socket == null || !_isConnected) {
      debugPrint("⚠️ Cannot emit JOIN_MEETING — not connected");
      return;
    }

    final payload = {
      "meetingId": meetingId,
      "userId": userId,
      "userName": userName,
    };
    _socket!.emit("JOIN_MEETING", payload);
    debugPrint("📡 JOIN_MEETING emitted with: $payload");
  }

  /// Emits LEAVE_MEETING event
  void emitLeaveMeeting(String meetingId, String userId, String userName) {
    if (_socket == null || !_isConnected) return;

    final payload = {
      "meetingId": meetingId,
      "userId": userId,
      "userName": userName,
    };
    _socket!.emit("LEAVE_MEETING", payload);
    debugPrint("👋 LEAVE_MEETING emitted for $payload in meeting $meetingId");
  }

  /// Generic custom emitter
  void emit(String event, dynamic data) {
    if (_socket == null || !_isConnected) return;
    _socket!.emit(event, data);
  }

  // ============================================================
  // 🔹 LISTENERS (Callbacks)
  // ============================================================

  void onExistingParticipants(Function(List<dynamic>) callback) {
    _socket?.off("EXISTING_PARTICIPANTS");
    _socket?.on("EXISTING_PARTICIPANTS", (data) {
      if (data is List) {
        debugPrint("👥 Received existing participants: $data");
        callback(data);
      } else {
        debugPrint("⚠️ Unexpected EXISTING_PARTICIPANTS format: $data");
      }
    });
  }

  void onUserJoined(Function(Map<String, dynamic>) callback) {
    _socket?.off("USER_JOINED");
    _socket?.on("USER_JOINED", (data) {
      if (data != null) {
        final map = Map<String, dynamic>.from(data);
        debugPrint("👋 USER_JOINED event: $map");
        callback(map);
      }
    });
  }

  void onUserLeft(Function(Map<String, dynamic>) callback) {
    _socket?.off("USER_LEFT");
    _socket?.on("USER_LEFT", (data) {
      if (data != null) {
        final map = Map<String, dynamic>.from(data);
        debugPrint("🚪 USER_LEFT event: $map");
        callback(map);
      }
    });
  }

  void onDisconnect(Function() callback) {
    _socket?.on("disconnect", (_) {
      debugPrint("🚪 Disconnected from server");
      callback();
    });
  }

  // ============================================================
  // 🔹 LIFECYCLE
  // ============================================================

  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
      debugPrint("🔌 Socket cleanly disconnected");
    }
  }

  void reconnect() {
    if (_socket == null) return;
    _socket!.connect();
    debugPrint("🔁 Manual reconnection attempt...");
  }
}
