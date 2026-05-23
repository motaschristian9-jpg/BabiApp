import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:async';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:http/http.dart' as http;
import 'models.dart';

class AppState extends ChangeNotifier {
  // Active User Profile (Either partner 1 or partner 2)
  bool _isPartner1Active = true;
  bool get isPartner1Active => _isPartner1Active;

  // Login state tracking
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  String? _loggedInUserName;
  String? get loggedInUserName => _loggedInUserName;

  String? _loggedInUserAvatar;
  String? get loggedInUserAvatar => _loggedInUserAvatar;

  // Online presence tracking
  final Set<String> _onlineUsers = {};
  bool get isPartnerOnline => _onlineUsers.contains(otherUserName);

  Future<bool> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _isPartner1Active = data['isPartner1'] as bool;
        _isLoggedIn = true;
        _loggedInUserName = data['name'] as String?;
        _loggedInUserAvatar = data['avatar'] as String?;
        notifyListeners();
        // Announce our presence to the server
        _sendWebSocketAction('USER_IDENTIFY', {'userName': _loggedInUserName});
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error logging in: $e");
      return false;
    }
  }

  void logout() {
    _isLoggedIn = false;
    _loggedInUserName = null;
    _loggedInUserAvatar = null;
    notifyListeners();
  }

  // Couple Info
  late CoupleProfile _coupleProfile;
  CoupleProfile get coupleProfile => _coupleProfile;

  // Active User Helpers
  String get currentUserName => _isPartner1Active ? _coupleProfile.partner1Name : _coupleProfile.partner2Name;
  String get currentUserAvatar => _isPartner1Active ? _coupleProfile.partner1Avatar : _coupleProfile.partner2Avatar;
  String get otherUserName => _isPartner1Active ? _coupleProfile.partner2Name : _coupleProfile.partner1Name;
  String get otherUserAvatar => _isPartner1Active ? _coupleProfile.partner2Avatar : _coupleProfile.partner1Avatar;

  // Dynamic Lists
  final List<Post> _posts = [];
  List<Post> get posts => List.unmodifiable(_posts..sort((a, b) => b.timestamp.compareTo(a.timestamp)));

  final List<ChatMessage> _chatMessages = [];
  final Set<String> _locallyDeletedMessageIds = {};
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages
      .where((m) => !_locallyDeletedMessageIds.contains(m.id))
      .toList()
    ..sort((a, b) => a.timestamp.compareTo(b.timestamp)));

  // --- MOOD & STICKY NOTES STATE ---
  Mood? _partner1Mood;
  Mood? _partner2Mood;
  Mood? get partner1Mood => _partner1Mood;
  Mood? get partner2Mood => _partner2Mood;

  Mood? get activeUserMood => _isPartner1Active ? _partner1Mood : _partner2Mood;
  Mood? get otherUserMood => _isPartner1Active ? _partner2Mood : _partner1Mood;

  final List<StickyNote> _stickyNotes = [];
  List<StickyNote> get stickyNotes => List.unmodifiable(_stickyNotes..sort((a, b) => b.timestamp.compareTo(a.timestamp)));

  // Real-Time WebSocket and Sync state
  WebSocketChannel? _channel;
  bool _isConnected = false;
  bool get isConnected => _isConnected;
  Timer? _reconnectTimer;
  final String _wsUrl = 'ws://localhost:3000';
  final String _uploadUrl = 'http://localhost:3000/upload';

  AppState() {
    _initializeSeedData();
    _connectWebSocket();
  }

  @override
  void dispose() {
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    super.dispose();
  }

  void _initializeSeedData() {
    // 1. Anniversary Date pre-set to August 23, 2025
    _coupleProfile = CoupleProfile(
      partner1Name: "Christian Orlan Motas",
      partner2Name: "Rogelyn Nepa",
      partner1Avatar: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=256",
      partner2Avatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=256",
      anniversaryDate: DateTime(2025, 8, 23, 0, 0),
      password: "password123",
    );

    // 2. Populate Seed News Feed Posts
    _posts.addAll([
      Post(
        id: "post1",
        authorName: "Rogelyn Nepa",
        authorAvatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=256",
        content: "Throwback to our beach trip last summer! Can we go back already? 🌊☀️",
        imageUrl: "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=600",
        timestamp: DateTime(2026, 4, 15, 14, 30),
        likes: ["Christian Orlan Motas"],
        comments: [
          Comment(
            id: "c1",
            authorName: "Christian Orlan Motas",
            authorAvatar: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=256",
            content: "We should plan another trip next month! Best times ever.",
            timestamp: DateTime(2026, 4, 15, 14, 45),
          )
        ],
      ),
      Post(
        id: "post2",
        authorName: "Christian Orlan Motas",
        authorAvatar: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=256",
        content: "Finally visited the rooftop cafe today! The view was spectacular but not as spectacular as you ❤️",
        imageUrl: "https://images.unsplash.com/photo-1526401485004-46910ecc8e51?q=80&w=600",
        timestamp: DateTime(2026, 5, 1, 19, 15),
        likes: ["Rogelyn Nepa"],
        comments: [],
      ),
      Post(
        id: "post3",
        authorName: "Rogelyn Nepa",
        authorAvatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=256",
        content: "Just a cozy rainy Sunday evening with warm cocoa. Thinking of you! ☕🌧️",
        timestamp: DateTime(2026, 5, 20, 18, 0),
        likes: [],
        comments: [],
      ),
    ]);

    // 3. Populate Seed Chat Messages
    _chatMessages.addAll([
      ChatMessage(
        id: "msg1",
        senderName: "Rogelyn Nepa",
        content: "Hey baby, did you see the post I uploaded to our feed?",
        timestamp: DateTime(2026, 5, 23, 10, 0),
      ),
      ChatMessage(
        id: "msg2",
        senderName: "Christian Orlan Motas",
        content: "Yes! It's so beautiful, we look so happy there! 🥰",
        timestamp: DateTime(2026, 5, 23, 10, 2),
        reaction: "❤️",
      ),
      ChatMessage(
        id: "msg3",
        senderName: "Rogelyn Nepa",
        content: "I love you so much!",
        timestamp: DateTime(2026, 5, 23, 10, 5),
      ),
      ChatMessage(
        id: "msg4",
        senderName: "Christian Orlan Motas",
        content: "I love you more! Talk to you later, just heading into a meeting.",
        timestamp: DateTime(2026, 5, 23, 10, 6),
      ),
    ]);

    // Populate Initial Partner Moods
    _partner1Mood = Mood(
      userName: "Christian Orlan Motas",
      emoji: "🥰",
      note: "Building BabiApp for Rogelyn! 💖",
      timestamp: DateTime.now(),
    );
    _partner2Mood = Mood(
      userName: "Rogelyn Nepa",
      emoji: "🥺",
      note: "Waiting for my love 💑",
      timestamp: DateTime.now(),
    );

    // Populate Seed Sticky Love Notes
    _stickyNotes.addAll([
      StickyNote(
        id: "note1",
        authorName: "Rogelyn Nepa",
        content: "Remember to drink water today and take a tiny break! You're working so hard! 💖",
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        colorHex: 0xFFFFF0F2, // Marshmallow Pink
      ),
      StickyNote(
        id: "note2",
        authorName: "Christian Orlan Motas",
        content: "Can't wait for our Friday picnic date at the park! I'll bring the sandwiches! 🧺🥪",
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        colorHex: 0xFFF3EFFF, // Sweet Lavender
      ),
    ]);
  }

  // --- WEBSOCKET SYNC CONNECTION LOGIC ---
  void _connectWebSocket() {
    _reconnectTimer?.cancel();
    try {
      debugPrint("Attempting real-time WebSocket connection to $_wsUrl...");
      _channel = WebSocketChannel.connect(Uri.parse(_wsUrl));
      
      _channel!.stream.listen(
        (message) {
          _isConnected = true;
          _handleWebSocketMessage(message);
        },
        onError: (error) {
          debugPrint("WebSocket Error: $error");
          _handleDisconnect();
        },
        onDone: () {
          debugPrint("WebSocket connection closed by host.");
          _handleDisconnect();
        },
      );
    } catch (e) {
      debugPrint("Failed to establish WebSocket: $e");
      _handleDisconnect();
    }
  }

  void _handleDisconnect() {
    _isConnected = false;
    _channel = null;
    notifyListeners();
    
    // Attempt automatic reconnection every 5 seconds
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      _connectWebSocket();
    });
  }

  void _sendWebSocketAction(String type, Map<String, dynamic> payload) {
    if (_isConnected && _channel != null) {
      final actionJson = jsonEncode({
        'type': type,
        'payload': payload,
      });
      _channel!.sink.add(actionJson);
    }
  }

  void _handleWebSocketMessage(dynamic messageString) {
    try {
      final Map<String, dynamic> action = jsonDecode(messageString);
      final String type = action['type'];
      final payload = action['payload'];
      
      debugPrint("Received backend sync payload: $type");
      
      switch (type) {
        case 'SYNC_STATE':
          // Re-populate state based on backend state.json data
          final postsData = payload['posts'] as List? ?? [];
          final chatsData = payload['chatMessages'] as List? ?? [];
          final notesData = payload['stickyNotes'] as List? ?? [];
          
          _posts.clear();
          _posts.addAll(postsData.map((p) => Post.fromJson(p)));

          _chatMessages.clear();
          _chatMessages.addAll(chatsData.map((m) => ChatMessage.fromJson(m)));

          _stickyNotes.clear();
          _stickyNotes.addAll(notesData.map((n) => StickyNote.fromJson(n)));

          if (payload['partner1Mood'] != null) {
            _partner1Mood = Mood.fromJson(payload['partner1Mood']);
          }
          if (payload['partner2Mood'] != null) {
            _partner2Mood = Mood.fromJson(payload['partner2Mood']);
          }
          if (payload['coupleProfile'] != null) {
            _coupleProfile = CoupleProfile.fromJson(payload['coupleProfile']);
          }
          break;
          
        case 'CREATE_POST':
          final newPost = Post.fromJson(payload);
          if (!_posts.any((p) => p.id == newPost.id)) {
            _posts.add(newPost);
          }
          break;
          
        case 'TOGGLE_LIKE':
          final String postId = payload['postId'];
          final String userName = payload['userName'];
          final index = _posts.indexWhere((p) => p.id == postId);
          if (index != -1) {
            final post = _posts[index];
            final newLikes = List<String>.from(post.likes);
            if (newLikes.contains(userName)) {
              newLikes.remove(userName);
            } else {
              newLikes.add(userName);
            }
            _posts[index] = post.copyWith(likes: newLikes);
          }
          break;
          
        case 'ADD_COMMENT':
          final String postId = payload['postId'];
          final comment = Comment.fromJson(payload['comment']);
          final index = _posts.indexWhere((p) => p.id == postId);
          if (index != -1) {
            final post = _posts[index];
            if (!post.comments.any((c) => c.id == comment.id)) {
              final newComments = List<Comment>.from(post.comments)..add(comment);
              _posts[index] = post.copyWith(comments: newComments);
            }
          }
          break;
          
        case 'SEND_MESSAGE':
          final newMsg = ChatMessage.fromJson(payload);
          if (!_chatMessages.any((m) => m.id == newMsg.id)) {
            _chatMessages.add(newMsg);
          }
          break;
          
        case 'DELETE_MESSAGE':
          final String msgId = payload['messageId'];
          _chatMessages.removeWhere((m) => m.id == msgId);
          break;
          
        case 'CLEAR_CHAT':
          _chatMessages.clear();
          break;
          
        case 'REACT_MESSAGE':
          final String messageId = payload['messageId'];
          final String? emoji = payload['emoji'];
          final index = _chatMessages.indexWhere((m) => m.id == messageId);
          if (index != -1) {
            final message = _chatMessages[index];
            _chatMessages[index] = message.copyWith(
              reaction: message.reaction == emoji ? null : emoji,
            );
          }
          break;
          
        case 'UPDATE_MOOD':
          final mood = Mood.fromJson(payload);
          if (mood.userName == _coupleProfile.partner1Name) {
            _partner1Mood = mood;
          } else {
            _partner2Mood = mood;
          }
          break;
          
        case 'ADD_NOTE':
          final note = StickyNote.fromJson(payload);
          if (!_stickyNotes.any((n) => n.id == note.id)) {
            _stickyNotes.add(note);
          }
          break;
          
        case 'UPDATE_NOTE':
          final String id = payload['id'];
          final String content = payload['content'];
          final index = _stickyNotes.indexWhere((n) => n.id == id);
          if (index != -1) {
            _stickyNotes[index] = _stickyNotes[index].copyWith(
              content: content,
              timestamp: DateTime.now(),
            );
          }
          break;
          
        case 'DELETE_NOTE':
          final String id = payload['id'];
          _stickyNotes.removeWhere((n) => n.id == id);
          break;
          
        case 'PRESENCE_UPDATE':
          final users = (payload['onlineUsers'] as List?)?.cast<String>() ?? [];
          _onlineUsers
            ..clear()
            ..addAll(users);
          break;

        case 'UPDATE_PROFILE':
          _coupleProfile = CoupleProfile.fromJson(payload);
          break;
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint("Error parsing incoming WebSocket message: $e");
    }
  }

  // --- PUBLIC API PHOTO UPLOAD ---
  Future<String?> uploadImage(Uint8List imageBytes, String filename) async {
    try {
      debugPrint("Uploading image bytes (${imageBytes.length} bytes) to local server...");
      final uri = Uri.parse(_uploadUrl);
      final request = http.MultipartRequest('POST', uri);
      
      final multipartFile = http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: filename,
      );
      request.files.add(multipartFile);
      
      final response = await request.send();
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = jsonDecode(responseBody);
        final imageUrl = jsonResponse['imageUrl'] as String?;
        debugPrint("Uploaded successfully! Hosted URL: $imageUrl");
        return imageUrl;
      } else {
        debugPrint("Failed to upload image. Status code: ${response.statusCode}");
        return null;
      }
    } catch (err) {
      debugPrint("Error during REST photo upload: $err");
      return null;
    }
  }

  // --- ACTIONS ---

  // 1. Toggle Partner Profile (Developer Helper)
  void switchActivePartner() {
    _isPartner1Active = !_isPartner1Active;
    notifyListeners();
  }

  // 2. Add New Feed Post
  void createPost(String content, {String? imageUrl}) {
    if (content.trim().isEmpty && imageUrl == null) return;
    
    final newPost = Post(
      id: "post_${DateTime.now().millisecondsSinceEpoch}",
      authorName: currentUserName,
      authorAvatar: currentUserAvatar,
      content: content,
      imageUrl: imageUrl,
      timestamp: DateTime.now(),
      likes: [],
      comments: [],
    );

    // Apply locally first to keep UI instant
    if (!_posts.any((p) => p.id == newPost.id)) {
      _posts.add(newPost);
      notifyListeners();
    }

    // Sync to backend
    _sendWebSocketAction('CREATE_POST', newPost.toJson());
  }

  // 3. Toggle Like on a Post
  void toggleLike(String postId) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      final newLikes = List<String>.from(post.likes);
      if (newLikes.contains(currentUserName)) {
        newLikes.remove(currentUserName);
      } else {
        newLikes.add(currentUserName);
      }
      _posts[index] = post.copyWith(likes: newLikes);
      notifyListeners();

      // Sync to backend
      _sendWebSocketAction('TOGGLE_LIKE', {
        'postId': postId,
        'userName': currentUserName,
      });
    }
  }

  // 4. Comment on a Post
  void addComment(String postId, String commentContent) {
    if (commentContent.trim().isEmpty) return;

    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      final newComment = Comment(
        id: "comment_${DateTime.now().millisecondsSinceEpoch}",
        authorName: currentUserName,
        authorAvatar: currentUserAvatar,
        content: commentContent,
        timestamp: DateTime.now(),
      );

      final newComments = List<Comment>.from(post.comments)..add(newComment);
      _posts[index] = post.copyWith(comments: newComments);
      notifyListeners();

      // Sync to backend
      _sendWebSocketAction('ADD_COMMENT', {
        'postId': postId,
        'comment': newComment.toJson(),
      });
    }
  }

  // 5. Send Chat Message
  void sendChatMessage(String content, {String? imageUrl}) {
    if (content.trim().isEmpty && imageUrl == null) return;

    final newMessage = ChatMessage(
      id: "msg_${DateTime.now().millisecondsSinceEpoch}",
      senderName: currentUserName,
      content: content,
      imageUrl: imageUrl,
      timestamp: DateTime.now(),
    );

    // Apply locally
    if (!_chatMessages.any((m) => m.id == newMessage.id)) {
      _chatMessages.add(newMessage);
      notifyListeners();
    }

    // Sync to backend
    _sendWebSocketAction('SEND_MESSAGE', newMessage.toJson());
  }

  // 6. Add Chat Reaction
  void reactToMessage(String messageId, String emoji) {
    final index = _chatMessages.indexWhere((m) => m.id == messageId);
    if (index != -1) {
      final message = _chatMessages[index];
      _chatMessages[index] = message.copyWith(
        reaction: message.reaction == emoji ? null : emoji,
      );
      notifyListeners();

      // Sync to backend
      _sendWebSocketAction('REACT_MESSAGE', {
        'messageId': messageId,
        'emoji': emoji,
      });
    }
  }

  // 6b. Unsend Message for Everyone (Server-wide delete)
  void unsendMessageForEveryone(String messageId) {
    _chatMessages.removeWhere((m) => m.id == messageId);
    notifyListeners();

    // Sync to backend
    _sendWebSocketAction('DELETE_MESSAGE', {
      'messageId': messageId,
    });
  }

  // 6c. Delete Message for Me Only (Local hide)
  void deleteMessageForMe(String messageId) {
    _locallyDeletedMessageIds.add(messageId);
    notifyListeners();
  }

  // 6d. Clear Chat for Everyone (Server-wide wipe)
  void clearChatForEveryone() {
    _chatMessages.clear();
    notifyListeners();

    // Sync to backend
    _sendWebSocketAction('CLEAR_CHAT', {});
  }

  // 6e. Clear Chat for Me Only (Local hide all)
  void clearChatForMeOnly() {
    for (var msg in _chatMessages) {
      _locallyDeletedMessageIds.add(msg.id);
    }
    notifyListeners();
  }

  // 7. Update Couples Profiles
  void updateProfiles({
    required String partner1Name,
    required String partner2Name,
    required String partner1Avatar,
    required String partner2Avatar,
    required DateTime anniversaryDate,
  }) {
    _coupleProfile = CoupleProfile(
      partner1Name: partner1Name,
      partner2Name: partner2Name,
      partner1Avatar: partner1Avatar,
      partner2Avatar: partner2Avatar,
      anniversaryDate: anniversaryDate,
      password: _coupleProfile.password,
    );
    notifyListeners();

    // Sync to backend
    _sendWebSocketAction('UPDATE_PROFILE', _coupleProfile.toJson());
  }

  // 7b. Update only the currently logged-in user's own name and avatar
  void updateMyProfile({required String name, required String avatar}) {
    if (_isPartner1Active) {
      _coupleProfile = CoupleProfile(
        partner1Name: name,
        partner2Name: _coupleProfile.partner2Name,
        partner1Avatar: avatar,
        partner2Avatar: _coupleProfile.partner2Avatar,
        anniversaryDate: _coupleProfile.anniversaryDate,
        password: _coupleProfile.password,
      );
    } else {
      _coupleProfile = CoupleProfile(
        partner1Name: _coupleProfile.partner1Name,
        partner2Name: name,
        partner1Avatar: _coupleProfile.partner1Avatar,
        partner2Avatar: avatar,
        anniversaryDate: _coupleProfile.anniversaryDate,
        password: _coupleProfile.password,
      );
    }
    // Also update loggedInUserAvatar to stay in sync
    _loggedInUserAvatar = avatar;
    _loggedInUserName = name;
    notifyListeners();

    // Sync to backend
    _sendWebSocketAction('UPDATE_PROFILE', _coupleProfile.toJson());
  }

  // 8. Update Password
  bool updatePassword(String oldPassword, String newPassword) {
    if (_coupleProfile.password == oldPassword) {
      _coupleProfile = _coupleProfile.copyWith(password: newPassword);
      notifyListeners();
      
      // Sync profile change (which includes password) to backend
      _sendWebSocketAction('UPDATE_PROFILE', _coupleProfile.toJson());
      return true;
    }
    return false;
  }

  // 9. Update Active Partner's Mood
  void updateMood(String emoji, String note) {
    final updatedMood = Mood(
      userName: currentUserName,
      emoji: emoji,
      note: note,
      timestamp: DateTime.now(),
    );

    if (_isPartner1Active) {
      _partner1Mood = updatedMood;
    } else {
      _partner2Mood = updatedMood;
    }
    notifyListeners();

    // Sync to backend
    _sendWebSocketAction('UPDATE_MOOD', updatedMood.toJson());
  }

  // 10. Add Sticky Love Note
  void addStickyNote(String content, int colorHex) {
    if (content.trim().isEmpty) return;

    final newNote = StickyNote(
      id: "note_${DateTime.now().millisecondsSinceEpoch}",
      authorName: currentUserName,
      content: content,
      timestamp: DateTime.now(),
      colorHex: colorHex,
    );

    // Apply locally
    if (!_stickyNotes.any((n) => n.id == newNote.id)) {
      _stickyNotes.add(newNote);
      notifyListeners();
    }

    // Sync to backend
    _sendWebSocketAction('ADD_NOTE', newNote.toJson());
  }

  // 11. Update Sticky Love Note
  void updateStickyNote(String id, String content) {
    final index = _stickyNotes.indexWhere((note) => note.id == id);
    if (index != -1) {
      _stickyNotes[index] = _stickyNotes[index].copyWith(
        content: content,
        timestamp: DateTime.now(),
      );
      notifyListeners();

      // Sync to backend
      _sendWebSocketAction('UPDATE_NOTE', {
        'id': id,
        'content': content,
        'timestamp': DateTime.now().toIso8601String(),
      });
    }
  }

  // 12. Delete Sticky Love Note
  void deleteStickyNote(String id) {
    _stickyNotes.removeWhere((note) => note.id == id);
    notifyListeners();

    // Sync to backend
    _sendWebSocketAction('DELETE_NOTE', {
      'id': id,
    });
  }
}

// ULTRA LIGHTWEIGHT ZERO-DEPENDENCY REACTIVE PROVIDER
class CouplesStateProvider extends InheritedNotifier<AppState> {
  const CouplesStateProvider({
    Key? key,
    required AppState state,
    required Widget child,
  }) : super(key: key, notifier: state, child: child);

  static AppState of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<CouplesStateProvider>();
    assert(provider != null, "No CouplesStateProvider found in widget tree.");
    return provider!.notifier!;
  }
}
