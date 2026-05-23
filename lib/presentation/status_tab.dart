import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../core/theme.dart';

class StatusTab extends StatefulWidget {
  const StatusTab({Key? key}) : super(key: key);

  @override
  State<StatusTab> createState() => _StatusTabState();
}

class _StatusTabState extends State<StatusTab> {
  Timer? _ticker;
  late DateTime _now;

  // Active inputs
  String _selectedEmoji = "🥰";
  final TextEditingController _moodNoteController = TextEditingController();
  final TextEditingController _stickyContentController = TextEditingController();
  int _selectedStickyColor = 0xFFFFF0F2; // Pink default

  // Settings controllers
  final TextEditingController _p1NameController = TextEditingController();
  final TextEditingController _p2NameController = TextEditingController();
  final TextEditingController _p1AvatarController = TextEditingController();
  final TextEditingController _p2AvatarController = TextEditingController();

  // Password controllers
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  final List<int> _pastelColors = [
    0xFFFFF0F2, // Marshmallow Pink
    0xFFF3EFFF, // Sweet Lavender
    0xFFFFF5EC, // Soft Peach
    0xFFEEFAF4, // Sweet Mint
  ];

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    // Live anniversary ticking counter
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _moodNoteController.dispose();
    _stickyContentController.dispose();
    _p1NameController.dispose();
    _p2NameController.dispose();
    _p1AvatarController.dispose();
    _p2AvatarController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = CouplesStateProvider.of(context);
    final profile = state.coupleProfile;
    final anniv = profile.anniversaryDate;

    // Time calculations
    final difference = _now.difference(anniv);
    final days = difference.inDays;
    final hours = difference.inHours % 24;
    final minutes = difference.inMinutes % 60;
    final seconds = difference.inSeconds % 60;

    // countdowns
    final nextAnniv = DateTime(_now.year + (anniv.month < _now.month || (anniv.month == _now.month && anniv.day < _now.day) ? 1 : 0), anniv.month, anniv.day);
    final daysToAnniv = nextAnniv.difference(_now).inDays;

    DateTime nextMonthsary;
    if (_now.day < anniv.day) {
      nextMonthsary = DateTime(_now.year, _now.month, anniv.day);
    } else {
      nextMonthsary = DateTime(_now.month == 12 ? _now.year + 1 : _now.year, _now.month == 12 ? 1 : _now.month + 1, anniv.day);
    }
    final daysToMonthsary = nextMonthsary.difference(_now).inDays;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text("Us 💝"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Playful Avatars & Header Bento Box
              _buildProfilesHeader(state, profile),
              const SizedBox(height: 16),

              // 2. Giant Real-time Relationship Counter Bento Box
              _buildAnniversaryCard(days, hours, minutes, seconds),
              const SizedBox(height: 16),

              // 3. Couples Interactive Mood Board Bento Box
              _buildMoodBoard(state),
              const SizedBox(height: 16),

              // 4. Love Sticky Notes Pinned Board Bento Box
              _buildStickyNotesBoard(state),
              const SizedBox(height: 16),

              // 5. Dual Countdown Bento Boxes (Monthsary & Anniversary)
              Row(
                children: [
                  Expanded(
                    child: _buildCountdownBox(
                      title: "Next Monthsary",
                      subtitle: "Every 23rd of the month",
                      daysLeft: daysToMonthsary,
                      colorLight: AppTheme.secondaryLight,
                      colorDeep: AppTheme.secondary,
                      icon: Icons.calendar_month,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCountdownBox(
                      title: "Anniversary",
                      subtitle: "Celebrating our love",
                      daysLeft: daysToAnniv,
                      colorLight: AppTheme.accentLavenderLight,
                      colorDeep: AppTheme.accentLavender,
                      icon: Icons.favorite,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 6. Quick Settings Bento Box
              _buildSettingsCard(state),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // HEADER PROFILE CARD
  Widget _buildProfilesHeader(AppState state, CoupleProfile profile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.bentoDecoration(color: AppTheme.surface),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: _buildAvatarIndicator(
              profile.partner1Name,
              profile.partner1Avatar,
              AppTheme.primary,
              state.isPartner1Active,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.favorite, color: AppTheme.primary, size: 28),
          ),
          Expanded(
            child: _buildAvatarIndicator(
              profile.partner2Name,
              profile.partner2Avatar,
              AppTheme.secondary,
              !state.isPartner1Active,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarIndicator(String name, String avatarUrl, Color accentColor, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive ? accentColor : AppTheme.border,
                  width: isActive ? 4.0 : 2.0,
                ),
              ),
            ),
            CircleAvatar(
              radius: 36,
              backgroundImage: NetworkImage(avatarUrl),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        // Always reserve the same height for the badge area
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: isActive ? accentColor.withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isActive
                ? Border.all(color: accentColor.withOpacity(0.3), width: 1)
                : null,
          ),
          child: Text(
            isActive ? "✦ Active" : " ",
            style: TextStyle(
              color: isActive ? accentColor : Colors.transparent,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  // TICKING ANNIVERSARY CARD
  Widget _buildAnniversaryCard(int days, int hours, int minutes, int seconds) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.bentoDecoration(
        color: AppTheme.primaryLight,
        borderColor: AppTheme.primary.withOpacity(0.7),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.stars, color: AppTheme.primary, size: 20),
              SizedBox(width: 6),
              Text(
                "DAYS OF UNCONDITIONAL LOVE",
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
              SizedBox(width: 6),
              Icon(Icons.stars, color: AppTheme.primary, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "$days Days",
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: AppTheme.textPrimary,
              letterSpacing: -1.0,
            ),
          ),
          const SizedBox(height: 16),
          // Time ticker blocks
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTimeBlock(hours.toString().padLeft(2, '0'), "Hours"),
              _buildTimeColon(),
              _buildTimeBlock(minutes.toString().padLeft(2, '0'), "Minutes"),
              _buildTimeColon(),
              _buildTimeBlock(seconds.toString().padLeft(2, '0'), "Seconds"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeBlock(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: AppTheme.bentoDecoration(
        color: AppTheme.surface,
        borderRadius: 16,
        borderWidth: 1.5,
        hasShadow: false,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeColon() {
    return const Text(
      ":",
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: AppTheme.primary,
      ),
    );
  }

  // INTERACTIVE MOOD BOARD
  Widget _buildMoodBoard(AppState state) {
    final myMood = state.activeUserMood;
    final partnerMood = state.otherUserMood;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.bentoDecoration(color: AppTheme.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Daily Mood Check-in ☀️",
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentLavenderLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.accentLavender.withOpacity(0.3), width: 1.5),
                ),
                child: const Text(
                  "Shared State",
                  style: TextStyle(color: AppTheme.accentLavender, fontSize: 10, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Display Partners' Current Moods
          Row(
            children: [
              Expanded(
                child: _buildMoodDisplayCard(
                  name: "You (${state.currentUserName})",
                  mood: myMood,
                  avatarUrl: state.currentUserAvatar,
                  isMe: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMoodDisplayCard(
                  name: state.otherUserName,
                  mood: partnerMood,
                  avatarUrl: state.otherUserAvatar,
                  isMe: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Update Mood Section
          const Divider(color: AppTheme.border, thickness: 1.5),
          const SizedBox(height: 8),
          const Text(
            "How are you feeling right now?",
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ["🥺", "🥰", "😴", "☀️", "💼"].map((emoji) {
              final isSelected = _selectedEmoji == emoji;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedEmoji = emoji;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryLight : AppTheme.scaffoldBackground,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? AppTheme.primary : AppTheme.border,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _moodNoteController,
            maxLength: 40,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: "Add a little note... (e.g. Craving snacks!)",
              hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              counterText: "",
              filled: true,
              fillColor: AppTheme.scaffoldBackground,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppTheme.border, width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppTheme.border, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppTheme.primary, width: 2.0),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                state.updateMood(_selectedEmoji, _moodNoteController.text);
                _moodNoteController.clear();
                FocusScope.of(context).unfocus();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Mood status updated successfully! 😊"),
                    backgroundColor: AppTheme.primary,
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppTheme.textPrimary, width: 2),
                ),
                elevation: 0,
              ),
              child: const Text(
                "Update My Mood Board",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodDisplayCard({
    required String name,
    required Mood? mood,
    required String avatarUrl,
    required bool isMe,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.bentoDecoration(
        color: isMe ? AppTheme.primaryLight : AppTheme.secondaryLight,
        borderColor: isMe ? AppTheme.primary.withOpacity(0.3) : AppTheme.secondary.withOpacity(0.3),
        borderRadius: 20,
        hasShadow: false,
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: NetworkImage(avatarUrl),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          if (mood != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Text(
                mood.emoji,
                style: const TextStyle(fontSize: 24),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              mood.note.isEmpty ? "Just vibing!" : mood.note,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ] else ...[
            const Icon(Icons.sentiment_neutral, size: 28, color: AppTheme.textSecondary),
            const SizedBox(height: 6),
            const Text(
              "No check-in yet",
              style: TextStyle(fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.w700),
            ),
          ]
        ],
      ),
    );
  }

  // STICKY NOTES PINBOARD
  Widget _buildStickyNotesBoard(AppState state) {
    final notes = state.stickyNotes;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.bentoDecoration(color: AppTheme.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Love Sticky Notes 📌",
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                "${notes.length} Pinned",
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Horizontal scrollable lists of notes
          if (notes.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30),
              decoration: BoxDecoration(
                color: AppTheme.scaffoldBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border, width: 1.5, style: BorderStyle.solid),
              ),
              child: Column(
                children: const [
                  Icon(Icons.push_pin_outlined, color: AppTheme.textSecondary, size: 28),
                  SizedBox(height: 8),
                  Text(
                    "No sticky notes yet!\nPin a sweet note for your partner below.",
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 160,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return _buildStickyNoteCard(note, state);
                },
              ),
            ),

          const SizedBox(height: 16),
          const Divider(color: AppTheme.border, thickness: 1.5),
          const SizedBox(height: 8),
          const Text(
            "Pin a new sweet message:",
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),

          // Add New Note Inputs
          TextField(
            controller: _stickyContentController,
            maxLength: 100,
            maxLines: 2,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: "Type something sweet...",
              hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              filled: true,
              fillColor: AppTheme.scaffoldBackground,
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppTheme.border, width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppTheme.border, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppTheme.primary, width: 2.0),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Pastel Color Selection Row & Pin Button
          Row(
            children: [
              Expanded(
                child: Row(
                  children: _pastelColors.map((colorVal) {
                    final isSelected = _selectedStickyColor == colorVal;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedStickyColor = colorVal;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(colorVal),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? AppTheme.textPrimary : AppTheme.border,
                            width: isSelected ? 2.5 : 1.5,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  if (_stickyContentController.text.trim().isEmpty) return;
                  state.addStickyNote(_stickyContentController.text, _selectedStickyColor);
                  _stickyContentController.clear();
                  FocusScope.of(context).unfocus();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Sweet note pinned to the board! 📌"),
                      backgroundColor: AppTheme.primary,
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  elevation: 0,
                ),
                icon: const Icon(Icons.push_pin, color: Colors.white, size: 16),
                label: const Text(
                  "Pin Note",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStickyNoteCard(StickyNote note, AppState state) {
    final noteColor = Color(note.colorHex);
    final isWrittenByMe = note.authorName == state.currentUserName;

    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: noteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A3E2D27),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Tape effect top center
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              transform: Matrix4.translationValues(0, -20, 0),
              width: 50,
              height: 15,
              color: Colors.white.withOpacity(0.4),
            ),
          ),

          // Note contents
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              // Author initial chip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      note.authorName,
                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppTheme.textPrimary),
                    ),
                  ),
                  if (isWrittenByMe)
                    GestureDetector(
                      onTap: () {
                        state.deleteStickyNote(note.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Sticky note deleted!"),
                            backgroundColor: Color(0xD9000000), // black85 equivalent
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: const Icon(Icons.cancel, size: 14, color: AppTheme.textPrimary),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    note.content,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // COUNTDOWN BOXES
  Widget _buildCountdownBox({
    required String title,
    required String subtitle,
    required int daysLeft,
    required Color colorLight,
    required Color colorDeep,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 140,
      decoration: AppTheme.bentoDecoration(
        color: colorLight,
        borderColor: colorDeep.withOpacity(0.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: colorDeep, size: 16),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colorDeep,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "$daysLeft days",
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SETTINGS CARD
  Widget _buildSettingsCard(AppState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.bentoDecoration(color: AppTheme.surface),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Settings ⚙️",
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          _buildSettingsTile(
            icon: Icons.manage_accounts_rounded,
            title: "Edit My Profile",
            subtitle: "Update your name and profile photo",
            color: AppTheme.primary,
            onTap: () => _showEditMyProfileSheet(state),
          ),
          const Divider(color: AppTheme.border, thickness: 1.5, height: 24),
          _buildSettingsTile(
            icon: Icons.fingerprint,
            title: "Change Security Code",
            subtitle: "Update app locks and passwords",
            color: AppTheme.accentLavender,
            onTap: () => _showChangePasswordSheet(state),
          ),
          const Divider(color: AppTheme.border, thickness: 1.5, height: 24),
          _buildSettingsTile(
            icon: Icons.logout_rounded,
            title: "Log Out",
            subtitle: "Sign out of your account",
            color: const Color(0xFFE53935),
            onTap: () => _showLogoutDialog(state),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }

  // USER-SPECIFIC PROFILE EDITOR BOTTOM SHEET
  void _showEditMyProfileSheet(AppState state) {
    final myNameController = TextEditingController(text: state.currentUserName);
    String previewAvatar = state.currentUserAvatar;
    bool isUploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                  24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 32),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Drag handle
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Edit My Profile",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Only your profile will be updated",
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Avatar picker at center
                    GestureDetector(
                      onTap: () async {
                        // Show options: Gallery, Camera, or URL
                        final choice = await showModalBottomSheet<String>(
                          context: context,
                          backgroundColor: AppTheme.surface,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: (ctx) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 36,
                                  height: 4,
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: AppTheme.border,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const Text(
                                  "Choose Photo Source",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _photoSourceTile(
                                  ctx,
                                  icon: Icons.photo_library_rounded,
                                  label: "Choose from Gallery",
                                  value: "gallery",
                                  color: AppTheme.primary,
                                ),
                                const SizedBox(height: 8),
                                _photoSourceTile(
                                  ctx,
                                  icon: Icons.camera_alt_rounded,
                                  label: "Take a Photo",
                                  value: "camera",
                                  color: AppTheme.secondary,
                                ),
                                const SizedBox(height: 8),
                                _photoSourceTile(
                                  ctx,
                                  icon: Icons.link_rounded,
                                  label: "Paste Image URL",
                                  value: "url",
                                  color: AppTheme.accentLavender,
                                ),
                              ],
                            ),
                          ),
                        );

                        if (choice == null) return;

                        if (choice == 'url') {
                          final urlController = TextEditingController(text: previewAvatar);
                          final entered = await showDialog<String>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: AppTheme.surface,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              title: const Text(
                                "Paste Image URL",
                                style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.textPrimary),
                              ),
                              content: TextField(
                                controller: urlController,
                                autofocus: true,
                                style: const TextStyle(color: AppTheme.textPrimary),
                                decoration: InputDecoration(
                                  hintText: "https://example.com/photo.jpg",
                                  hintStyle: const TextStyle(color: AppTheme.textSecondary),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: AppTheme.border),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: AppTheme.primary, width: 2),
                                  ),
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text("Cancel", style: TextStyle(color: AppTheme.textSecondary)),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    elevation: 0,
                                  ),
                                  onPressed: () => Navigator.pop(ctx, urlController.text.trim()),
                                  child: const Text("Use URL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                                ),
                              ],
                            ),
                          );
                          if (entered != null && entered.isNotEmpty) {
                            setSheetState(() => previewAvatar = entered);
                          }
                        } else {
                          final source = choice == 'camera' ? ImageSource.camera : ImageSource.gallery;
                          final picker = ImagePicker();
                          final picked = await picker.pickImage(
                            source: source,
                            imageQuality: 85,
                            maxWidth: 512,
                          );
                          if (picked != null) {
                            setSheetState(() => isUploading = true);
                            final bytes = await picked.readAsBytes();
                            final url = await state.uploadImage(bytes, picked.name);
                            setSheetState(() {
                              isUploading = false;
                              if (url != null) previewAvatar = url;
                            });
                          }
                        }
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppTheme.primary, width: 3.5),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primary.withOpacity(0.25),
                                  blurRadius: 16,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                          CircleAvatar(
                            radius: 50,
                            backgroundImage: NetworkImage(previewAvatar),
                          ),
                          if (isUploading)
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.black45,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 3,
                                ),
                              ),
                            )
                          else
                            Positioned(
                              bottom: 4,
                              right: 4,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppTheme.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Tap to change photo",
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Name field
                    TextField(
                      controller: myNameController,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        labelText: "Your Name",
                        labelStyle: const TextStyle(color: AppTheme.textSecondary),
                        filled: true,
                        fillColor: AppTheme.scaffoldBackground,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppTheme.border, width: 1.5),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppTheme.border, width: 1.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isUploading
                            ? null
                            : () {
                                state.updateMyProfile(
                                  name: myNameController.text.trim().isEmpty
                                      ? state.currentUserName
                                      : myNameController.text.trim(),
                                  avatar: previewAvatar,
                                );
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Profile updated! 💕"),
                                    backgroundColor: AppTheme.primary,
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: AppTheme.textPrimary, width: 2),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Save Profile",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() => myNameController.dispose());
  }

  Widget _photoSourceTile(BuildContext ctx, {required IconData icon, required String label, required String value, required Color color}) {
    return InkWell(
      onTap: () => Navigator.pop(ctx, value),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: AppTheme.textSecondary, size: 18),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordSheet(AppState state) {
    _oldPasswordController.clear();
    _newPasswordController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Change Security Password 🔐",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _oldPasswordController,
                style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Old Password",
                  labelStyle: TextStyle(color: AppTheme.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primary)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newPasswordController,
                style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "New Password",
                  labelStyle: TextStyle(color: AppTheme.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primary)),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  final success = state.updatePassword(
                    _oldPasswordController.text,
                    _newPasswordController.text,
                  );
                  Navigator.pop(context);
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Password changed successfully! 🔐"),
                        backgroundColor: AppTheme.primary,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Failed to update: old password incorrect! ❌"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppTheme.textPrimary, width: 2),
                  ),
                  elevation: 0,
                ),
                child: const Text("Update Password", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLogoutDialog(AppState state) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.logout_rounded, color: Color(0xFFE53935), size: 32),
            ),
            const SizedBox(height: 12),
            const Text(
              "Log Out?",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: AppTheme.textPrimary,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: const Text(
          "You'll be signed out and need to log back in to access BabiApp.",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppTheme.border, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    "Stay",
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    state.logout();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Log Out",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
