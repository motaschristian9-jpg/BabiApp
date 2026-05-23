class CoupleProfile {
  final String partner1Name;
  final String partner2Name;
  final String partner1Avatar;
  final String partner2Avatar;
  final DateTime anniversaryDate;
  final String password;

  CoupleProfile({
    required this.partner1Name,
    required this.partner2Name,
    required this.partner1Avatar,
    required this.partner2Avatar,
    required this.anniversaryDate,
    required this.password,
  });

  CoupleProfile copyWith({
    String? partner1Name,
    String? partner2Name,
    String? partner1Avatar,
    String? partner2Avatar,
    DateTime? anniversaryDate,
    String? password,
  }) {
    return CoupleProfile(
      partner1Name: partner1Name ?? this.partner1Name,
      partner2Name: partner2Name ?? this.partner2Name,
      partner1Avatar: partner1Avatar ?? this.partner1Avatar,
      partner2Avatar: partner2Avatar ?? this.partner2Avatar,
      anniversaryDate: anniversaryDate ?? this.anniversaryDate,
      password: password ?? this.password,
    );
  }

  factory CoupleProfile.fromJson(Map<String, dynamic> json) {
    return CoupleProfile(
      partner1Name: json['partner1Name'] ?? '',
      partner2Name: json['partner2Name'] ?? '',
      partner1Avatar: json['partner1Avatar'] ?? '',
      partner2Avatar: json['partner2Avatar'] ?? '',
      anniversaryDate: DateTime.parse(json['anniversaryDate'] ?? DateTime.now().toIso8601String()),
      password: json['password'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'partner1Name': partner1Name,
      'partner2Name': partner2Name,
      'partner1Avatar': partner1Avatar,
      'partner2Avatar': partner2Avatar,
      'anniversaryDate': anniversaryDate.toIso8601String(),
      'password': password,
    };
  }
}

class Comment {
  final String id;
  final String authorName;
  final String authorAvatar;
  final String content;
  final DateTime timestamp;

  Comment({
    required this.id,
    required this.authorName,
    required this.authorAvatar,
    required this.content,
    required this.timestamp,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? '',
      authorName: json['authorName'] ?? '',
      authorAvatar: json['authorAvatar'] ?? '',
      content: json['content'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class Post {
  final String id;
  final String authorName;
  final String authorAvatar;
  final String content;
  final String? imageUrl;
  final String? videoUrl;
  final DateTime timestamp;
  final List<String> likes; // Names of partners who liked it
  final List<Comment> comments;

  Post({
    required this.id,
    required this.authorName,
    required this.authorAvatar,
    required this.content,
    this.imageUrl,
    this.videoUrl,
    required this.timestamp,
    required this.likes,
    required this.comments,
  });

  Post copyWith({
    List<String>? likes,
    List<Comment>? comments,
  }) {
    return Post(
      id: id,
      authorName: authorName,
      authorAvatar: authorAvatar,
      content: content,
      imageUrl: imageUrl,
      videoUrl: videoUrl,
      timestamp: timestamp,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
    );
  }

  factory Post.fromJson(Map<String, dynamic> json) {
    var commentsList = json['comments'] as List? ?? [];
    return Post(
      id: json['id'] ?? '',
      authorName: json['authorName'] ?? '',
      authorAvatar: json['authorAvatar'] ?? '',
      content: json['content'] ?? '',
      imageUrl: json['imageUrl'],
      videoUrl: json['videoUrl'],
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      likes: List<String>.from(json['likes'] ?? []),
      comments: commentsList.map((c) => Comment.fromJson(c)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'content': content,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'timestamp': timestamp.toIso8601String(),
      'likes': likes,
      'comments': comments.map((c) => c.toJson()).toList(),
    };
  }
}

class ChatMessage {
  final String id;
  final String senderName;
  final String content;
  final String? imageUrl;
  final DateTime timestamp;
  final String? reaction;

  ChatMessage({
    required this.id,
    required this.senderName,
    required this.content,
    this.imageUrl,
    required this.timestamp,
    this.reaction,
  });

  ChatMessage copyWith({
    String? reaction,
  }) {
    return ChatMessage(
      id: id,
      senderName: senderName,
      content: content,
      imageUrl: imageUrl,
      timestamp: timestamp,
      reaction: reaction ?? this.reaction,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      senderName: json['senderName'] ?? '',
      content: json['content'] ?? '',
      imageUrl: json['imageUrl'],
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      reaction: json['reaction'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderName': senderName,
      'content': content,
      'imageUrl': imageUrl,
      'timestamp': timestamp.toIso8601String(),
      'reaction': reaction,
    };
  }
}

class Mood {
  final String userName;
  final String emoji;       // Preset emojis: 🥺, 🥰, 😴, ☀️, 💼
  final String note;        // Cute mood notes like "Craving ice cream!"
  final DateTime timestamp;

  Mood({
    required this.userName,
    required this.emoji,
    required this.note,
    required this.timestamp,
  });

  factory Mood.fromJson(Map<String, dynamic> json) {
    return Mood(
      userName: json['userName'] ?? '',
      emoji: json['emoji'] ?? '🥰',
      note: json['note'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'emoji': emoji,
      'note': note,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

class StickyNote {
  final String id;
  final String authorName;
  final String content;
  final DateTime timestamp;
  final int colorHex; // Store color as hex int (e.g. 0xFFFFF0F2) for pastels

  StickyNote({
    required this.id,
    required this.authorName,
    required this.content,
    required this.timestamp,
    required this.colorHex,
  });

  StickyNote copyWith({
    String? content,
    DateTime? timestamp,
    int? colorHex,
  }) {
    return StickyNote(
      id: id,
      authorName: authorName,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  factory StickyNote.fromJson(Map<String, dynamic> json) {
    return StickyNote(
      id: json['id'] ?? '',
      authorName: json['authorName'] ?? '',
      content: json['content'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      colorHex: json['colorHex'] ?? 0xFFFFF0F2,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorName': authorName,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'colorHex': colorHex,
    };
  }
}
