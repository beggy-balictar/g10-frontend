import 'package:ai_assistant_frontend/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui_web' as ui;
import 'package:web/web.dart' as web;

/// ---------------------------------------------------------------------------
/// TOP NAV
/// ---------------------------------------------------------------------------

class _TopNav extends StatefulWidget {
  const _TopNav();

  @override
  State<_TopNav> createState() => _TopNavState();
}

class _TopNavState extends State<_TopNav> {
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 620;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [ Color(0xFF1A0A0A), Color(0xFF0F0505) ],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            /// NAV BAR
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 14 : 24,
                vertical: isMobile ? 6 : 10,
              ),
              child: Row(
                mainAxisAlignment:
                    isMobile ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/Logo_white.png',
                    height: isMobile ? 45 : 50,
                  ).animate().fadeIn(duration: 400.ms),

                  if (!isMobile) ...[
                    const Spacer(),
                    _NavButton(label: 'Home', onTap: () {
                      if (kIsWeb) web.window.open('https://stdominiccollege.edu.ph/', '_blank');
                    }),
                    const SizedBox(width: 8),
                    _NavButton(label: 'Account', onTap: () {
                      // No logic — interface only
                    }),
                  ]
                  else
                    IconButton(
                      icon: Icon(
                        _menuOpen ? Icons.close : Icons.menu,
                        color: Colors.white,
                      ),
                      onPressed: () => setState(() => _menuOpen = !_menuOpen),
                    )
                ],
              ),
            ),

            /// MOBILE MENU
            if (isMobile)
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: _menuOpen ? 200 : 0),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Opacity(
                      opacity: _menuOpen ? 1 : 0,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B0000).withValues(alpha: .95),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            _DropdownItem(
                              label: 'Home',
                              onTap: () {
                                setState(() => _menuOpen = false);
                                if (kIsWeb) web.window.open('https://stdominiccollege.edu.ph/', '_blank');
                              },
                            ),
                            const Divider(color: Colors.white24),
                            _DropdownItem(
                              label: 'Account',
                              onTap: () {
                                setState(() => _menuOpen = false);
                              },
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
      ),
    );
  }
}

class _DropdownItem extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _DropdownItem({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 15)),
        ),
      );
}

class _NavButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _NavButton({required this.label, required this.onTap});

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _hover ? Colors.white.withValues(alpha: .1) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
}

/// ---------------------------------------------------------------------------
/// CHAT PAGE
/// ---------------------------------------------------------------------------

class AssistantPage extends StatefulWidget {
  final String userEmail;

  const AssistantPage({super.key, required this.userEmail});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  /// RESPONSES MAP (your original quick-reply map)
  late final Map<String, _AssistantResponse> _responses = <String, _AssistantResponse>{
    'apply': _AssistantResponse(
      reply: 'To apply to SDCA: \n\n1.) Fill out the online application form, \n\n2.) Submit your PSA birth certificate and report card, \n\n3.) Pay the ₱500 application fee, \n\n4.) Wait for the confirmation email within 3-5 business days.',
      buttons: const [
        _QuickButton(label: 'Apply Now', icon: Icons.rocket_launch, action: 'apply'),
        _QuickButton(label: 'Admission Checklist', icon: Icons.checklist, action: 'apply/checklist'),
        _QuickButton(label: 'Contact Admissions', icon: Icons.support_agent, action: 'contact/admissions'),
      ],
      followUp: 'Would you like to see the complete admission requirements?',
    ),
    'programs': _AssistantResponse(
      reply: 'SDCA offers diverse programs including: \n\n🩺 BS Nursing, \n\n💼 BS Business Administration, \n\n💻 BS Computer Science, \n\n👨‍🏫 BS Education, \n\n🏨 BS Hospitality Management, \n\nand more. Each program is designed with industry-relevant curriculum and experienced faculty.',
      buttons: const [
        _QuickButton(label: 'View All Programs', icon: Icons.menu_book, action: 'programs'),
        _QuickButton(label: 'Program Details', icon: Icons.description, action: 'programs/details'),
        _QuickButton(label: 'Career Paths', icon: Icons.work, action: 'programs/careers'),
      ],
      followUp: 'Which program interests you? I can provide specific details!',
    ),
    'fees': _AssistantResponse(
      reply: 'Tuition fees vary by program: \n\nBS Nursing ₱40,000–₱50,000/sem, \n\nBS Computer Science ₱35,000–₱45,000/sem, \n\nBS Business Administration ₱30,000–₱40,000/sem. \n\nFees include lab costs and may have payment plan options.',
      buttons: const [
        _QuickButton(label: 'View Full Fee Breakdown', icon: Icons.savings, action: 'fees'),
        _QuickButton(label: 'Payment Schedule', icon: Icons.schedule, action: 'fees/payment'),
        _QuickButton(label: 'Scholarships', icon: Icons.workspace_premium, action: 'scholarship'),
      ],
      followUp: 'Would you like information about scholarships and payment plans?',
    ),
    'location': _AssistantResponse(
      reply: 'St. Dominic College of Asia is located at EMILIO AGUINALDO HIGHWAY TALABA III, CITY OF BACOOR, PHILIPPINES 4102. \n\nWe\'re easily accessible via public transportation and have ample parking for students and visitors. (Use View Map for directions.)',
      buttons: const [
        _QuickButton(label: 'View Map', icon: Icons.map, action: 'location/map'),
        _QuickButton(label: 'Transportation Guide', icon: Icons.directions_bus, action: 'transport'),
        _QuickButton(label: 'Contact Us', icon: Icons.call, action: 'contact'),
      ],
      followUp: 'Need directions or transportation options from your area?',
    ),
    'transport': _AssistantResponse(
      reply: '🚌 Transportation Guide\n\nFrom Dasmariñas Bayan:\n• Ride a tricycle or jeepney to Golden City Subdivision.\n• Stop at St. Dominic College of Asia.\n\nFrom Imus or Bacoor:\n• Ride a jeepney or bus going to Dasmariñas.\n• Transfer to a tricycle going to Golden City Subdivision.\n\n🚗 Private Vehicle:\n• Enter via Salawag Road and follow signs to SDCA.',
      buttons: const [
        _QuickButton(label: 'View Map', icon: Icons.map, action: 'location/map'),
        _QuickButton(label: 'Contact Us', icon: Icons.call, action: 'contact'),
      ],
      followUp: 'Would you like help with specific directions from your area?',
    ),
    'enrollment': _AssistantResponse(
      reply: 'Enrollment process: 1) Complete admission requirements and get accepted, 2) Submit enrollment forms to the Registrar, 3) Pay tuition fees at the Finance Office, 4) Receive your class schedule, 5) Attend orientation. Enrollment periods are typically 2-3 weeks before each semester.',
      buttons: const [
        _QuickButton(label: 'Enrollment Guide', icon: Icons.menu_book, action: 'enrollment'),
        _QuickButton(label: 'Requirements List', icon: Icons.checklist, action: 'enrollment/requirements'),
        _QuickButton(label: 'Important Dates', icon: Icons.calendar_month, action: 'calendar'),
      ],
      followUp: 'Need help with a specific enrollment step?',
    ),
    'schedule': _AssistantResponse(
      reply: 'Class schedules are available through the Student Portal after enrollment. You can view your schedule, room assignments, instructor details, and any schedule changes online. For schedule concerns or conflicts, contact the Registrar\'s Office.',
      buttons: const [
        _QuickButton(label: 'Student Portal', icon: Icons.desktop_windows, action: 'portal'),
        _QuickButton(label: 'Contact Registrar', icon: Icons.contact_phone, action: 'contact/registrar'),
        _QuickButton(label: 'Academic Calendar', icon: Icons.calendar_month, action: 'calendar'),
      ],
      followUp: 'Do you need help accessing the Student Portal?',
    ),
    'contact': _AssistantResponse(
      reply: '📞 Contact Information\n\nBasic Education\n📱 +63 998 551 7972\n✉️ bedadmission@sdca.edu.ph\n\nHigher Education\n📱 +63 998 551 8001\n✉️ hedadmission@sdca.edu.ph\n\nSchool of Medicine\n📱 +63 998 551 8021\n✉️ som_admission@sdca.edu.ph\n\n🕐 Office Hours\nMon–Fri: 8:00 AM – 5:00 PM\nSat: 8:00 AM – 12:00 PM\n\n🏫 Visit the Admin Building for in-person assistance.',
      buttons: const [
        _QuickButton(label: 'Send Message', icon: Icons.mail_outline, action: 'message'),
        _QuickButton(label: 'Social Media', icon: Icons.share, action: 'social'),
      ],
      followUp: 'Which office would you like to contact?',
    ),
    'scholarship': _AssistantResponse(
      reply: 'SDCA offers various scholarships: Academic Excellence (based on grades), Athletic Scholarships, Financial Assistance, Employee Dependents, and External Scholarships. Requirements vary by scholarship type. Applications are typically reviewed each semester.',
      buttons: const [
        _QuickButton(label: 'Scholarship Programs', icon: Icons.workspace_premium, action: 'scholarship'),
        _QuickButton(label: 'Application Form', icon: Icons.assignment, action: 'scholarship/apply'),
        _QuickButton(label: 'Contact Financial Aid', icon: Icons.support_agent, action: 'contact/financial-aid'),
      ],
      followUp: 'Which scholarship program would you like to know more about?',
    ),
    'default': _AssistantResponse(
      reply: "I'm here to help with admissions, enrollment, tuition, schedules, programs, and campus services. Could you please clarify your question? You can ask about applications, view programs, check fees, or get contact information.",
      buttons: const [
        _QuickButton(label: 'View FAQs', icon: Icons.help_outline, action: 'faq'),
        _QuickButton(label: 'Contact Support', icon: Icons.support_agent, action: 'contact'),
        _QuickButton(label: 'Visit Homepage', icon: Icons.home, action: 'home'),
      ],
      followUp: 'What specific information do you need?',
    ),
  };

  /// CHAT LIST
  final List<_ChatMessage> _messages = <_ChatMessage>[];

  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _seedGreeting();
    _scroll.addListener(() {
      final nowScrolled = _scroll.hasClients && _scroll.offset > 2;
      if (nowScrolled != _scrolled) {
        setState(() => _scrolled = nowScrolled);
      }
    });

    // Load saved inquiries (history) from backend
    _loadHistory();

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom(jump: true));
  }

  void _seedGreeting() {
    _messages.add(
      _ChatMessage(
        fromUser: false,
        text: "Hi there! 👋\nWelcome to SDCA Virtual Assistant.\nHow may I help you today?",
        buttons: const [
          _QuickButton(label: 'Apply to SDCA', icon: Icons.edit, action: 'apply'),
          _QuickButton(label: 'View Programs', icon: Icons.menu_book, action: 'programs'),
          _QuickButton(label: 'Tuition & Fees', icon: Icons.payments, action: 'fees'),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Load this user's previous inquiries from the backend
  // -------------------------------------------------------------------------
  Future<void> _loadHistory() async {
    try {
      final json = await ApiService.getInquiryHistory(widget.userEmail);
      if (!mounted) return;

      final list = json["data"];
      if (json["success"] != true || list is! List || list.isEmpty) return;

      // Backend returns newest first; show oldest first, above the greeting.
      final history = <_ChatMessage>[];
      for (final item in list.reversed) {
        history.add(_ChatMessage(
          fromUser: true,
          text: item["inquiryText"] ?? "",
          inquiryId: item["_id"], // needed to rate the answer
        ));
        history.add(_ChatMessage(
          fromUser: false,
          text: item["aiResponse"] ?? "",
          inquiryId: item["_id"],
        ));
      }

      setState(() => _messages.insertAll(0, history));
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom(jump: true));
    } catch (e) {
      if (mounted) _showError("Cannot connect to server to load your history.");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _removeTypingBubble() {
    setState(() => _messages.removeWhere((m) => m.isTyping));
  }

  // -------------------------------------------------------------------------
  // Send an inquiry to the backend; returns true if it answered
  // -------------------------------------------------------------------------
  Future<bool> sendInquiryToServer(String inquiry) async {
    setState(() {
      _messages.add(const _ChatMessage(fromUser: false, isTyping: true));
    });
    _scrollToBottom();

    try {
      final json = await ApiService.sendInquiry(widget.userEmail, inquiry);
      if (!mounted) return false;
      _removeTypingBubble();

      final data = json["data"];
      if (json["success"] == true && data is Map) {
        setState(() {
          _messages.add(_ChatMessage(
            fromUser: false,
            text: data["aiResponse"] ?? "",
            inquiryId: data["inquiry"]?["_id"],
          ));
        });
        _scrollToBottom();
        return true;
      }

      _showError(json["message"] ?? "Server error.");
      return false;
    } catch (e) {
      if (!mounted) return false;
      _removeTypingBubble();
      _showError("Cannot connect to server.");
      return false;
    }
  }

  // Existing method — now attempts backend first, falls back to local _respond()
  void _sendUserMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(fromUser: true, text: trimmed));
    });

    _controller.clear();
    _scrollToBottom();

    // Attempt to send to backend; if backend fails, use local responder
    sendInquiryToServer(trimmed).then((backendSucceeded) {
      if (!backendSucceeded && mounted) {
        // fallback to local logic so user still gets a response
        _respond(trimmed);
      }
    });
  }

  void _respond(String userText) {
    // Show typing bubble immediately
    setState(() {
      _messages.add(const _ChatMessage(fromUser: false, isTyping: true));
    });
    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;

      setState(() {
        _messages.removeWhere((m) => m.isTyping == true);

        // Simple keyword matching to find appropriate response
        final msg = userText.toLowerCase().trim();
        String? responseKey;

        // Check if message matches any response key directly
        if (_responses.containsKey(msg)) {
          responseKey = msg;
        } else {
          // Check for common keywords
          if (msg.contains('location') || msg.contains('address') || msg.contains('where')) {
            responseKey = 'location';
          } else if (msg.contains('transport') || msg.contains('transportation') || msg.contains('directions')) {
            responseKey = 'transport';
          } else if (msg.contains('apply') || msg.contains('application') || msg.contains('admission')) {
            responseKey = 'apply';
          } else if (msg.contains('program') || msg.contains('course') || msg.contains('degree')) {
            responseKey = 'programs';
          } else if (msg.contains('fee') || msg.contains('tuition') || msg.contains('cost')) {
            responseKey = 'fees';
          } else if (msg.contains('enroll') || msg.contains('registration')) {
            responseKey = 'enrollment';
          } else if (msg.contains('schedule') || msg.contains('class')) {
            responseKey = 'schedule';
          } else if (msg.contains('contact') || msg.contains('phone') || msg.contains('email')) {
            responseKey = 'contact';
          } else if (msg.contains('scholarship') || msg.contains('financial aid')) {
            responseKey = 'scholarship';
          } else if (msg.contains('map') || msg.contains('view map')) {
            _messages.add(const _ChatMessage(fromUser: false, text: 'Campus Map', webViewType: 'map'));
            _scrollToBottom();
            return;
          }
        }

        // Use matched response or default
        final r = _responses[responseKey ?? 'default']!;
        _messages.add(_ChatMessage(
          fromUser: false,
          text: r.reply,
          buttons: r.buttons,
          followUp: r.followUp,
        ));
      });

      _scrollToBottom();
    });
  }

  void _scrollToBottom({bool jump = false}) {
    if (!_scroll.hasClients) return;
    final target = _scroll.position.maxScrollExtent + 120;
    if (jump) {
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
      return;
    }
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _handleQuickAction(String action) {
    final normalized = action.trim().toLowerCase();

    // Handle external URL navigation
    if (normalized == 'home' && kIsWeb) {
      web.window.open('https://stdominiccollege.edu.ph/', '_blank');
      return;
    }

    String? key;
    if (_responses.containsKey(normalized)) {
      key = normalized;
    } else if (normalized.contains('/')) {
      final first = normalized.split('/').first;
      if (_responses.containsKey(first)) key = first;
    }

    if (key != null || normalized == 'location/map') {
      // Show typing then answer
      setState(() => _messages.add(const _ChatMessage(fromUser: false, isTyping: true)));
      _scrollToBottom();
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;

        setState(() {
          _messages.removeWhere((m) => m.isTyping == true);
          if (normalized == 'location/map') {
            _messages.add(const _ChatMessage(fromUser: false, text: 'Campus Map', webViewType: 'map'));
          } else {
            final r = _responses[key!]!;
            _messages.add(_ChatMessage(
              fromUser: false,
              text: r.reply,
              buttons: r.buttons,
              followUp: r.followUp,
            ));
          }
        });

        _scrollToBottom();
      });
    } else {
      setState(() {
        _messages.add(const _ChatMessage(
          fromUser: false,
          text: "⚠️ Sorry, I couldn't find that section.",
        ));
      });
      _scrollToBottom();
    }
  }

  // -------------------------------------------------------
  // Rate an AI response (POST /api/feedback)
  // -------------------------------------------------------
  Future<void> sendFeedback(String inquiryId) async {
    int rating = 0;

    // Returns the chosen rating, or null if the user cancels.
    final chosenRating = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            "Rate this response",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          content: StatefulBuilder(
            builder: (context, setStateDialog) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      Icons.star,
                      size: 32,
                      color: index < rating ? Colors.amber : Colors.grey,
                    ),
                    onPressed: () {
                      setStateDialog(() {
                        rating = index + 1;
                      });
                    },
                  );
                }),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              child: const Text("Submit"),
              onPressed: () {
                if (rating == 0) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text("Please choose a rating.")),
                  );
                  return;
                }
                Navigator.pop(dialogContext, rating);
              },
            ),
          ],
        );
      },
    );

    if (chosenRating == null || !mounted) return;

    try {
      final result = await ApiService.submitFeedback(
        widget.userEmail,
        inquiryId,
        chosenRating,
        "",
      );
      if (!mounted) return;

      if (result["success"] != true) {
        _showError(result["message"] ?? "Could not submit your feedback.");
        return;
      }
    } catch (e) {
      if (mounted) _showError("Cannot connect to server.");
      return;
    }

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          "Thank you!",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        content: const Text(
          "Your feedback has been submitted successfully.",
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("OK"),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryRed = Color(0xFFB71C1C);
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 620;
    
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Full backdrop with multiple layers
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topRight,
                radius: 1.8,
                colors: [
                  const Color(0xFF1A0A0A),
                  const Color(0xFF150808),
                  const Color(0xFF0F0505),
                  const Color(0xFF0A0505),
                ],
                stops: const [0.0, 0.4, 0.7, 1.0],
              ),
            ),
          ),
          // Secondary gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.transparent,
                  const Color(0xFF1A0A0A).withValues(alpha: 0.3),
                  const Color(0xFF0F0505).withValues(alpha: 0.5),
                ],
              ),
            ),
          ),
          // Red accent glow overlay
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 0.8,
                colors: [
                  const Color(0xFFB71C1C).withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Subtle pattern overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  const Color(0xFF0A0505).withValues(alpha: 0.4),
                ],
              ),
            ),
          ),
          // Main content
          Column(
            children: [
              // Fixed navbar at top
              const _TopNav(),
              
              // Main chat interface
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1A0A0A).withValues(alpha: 0.6),
                        const Color(0xFF150808).withValues(alpha: 0.8),
                        const Color(0xFF0F0505).withValues(alpha: 0.9),
                      ],
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Padding(
                        padding: EdgeInsets.all(isMobile ? 8 : 16),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFF1A0F12).withValues(alpha: 0.98),
                                const Color(0xFF140708).withValues(alpha: 0.95),
                                const Color(0xFF0F0505).withValues(alpha: 0.92),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.3),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFB71C1C).withValues(alpha: 0.25),
                                blurRadius: 60,
                                spreadRadius: 4,
                              ),
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.8),
                                blurRadius: 50,
                                spreadRadius: 8,
                                offset: const Offset(0, 10),
                              ),
                              BoxShadow(
                                color: Colors.red.withValues(alpha: 0.1),
                                blurRadius: 30,
                                spreadRadius: -5,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: Column(
                              children: [
                                // Header bar with glass effect
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  height: isMobile ? 76 : 92,
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        primaryRed,
                                        const Color(0xFFC62828),
                                        const Color(0xFF9E1515),
                                        primaryRed.withValues(alpha: 0.98),
                                      ],
                                      stops: const [0.0, 0.3, 0.7, 1.0],
                                    ),
                                    boxShadow: _scrolled
                                        ? [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.5),
                                              blurRadius: 30,
                                              offset: const Offset(0, 10),
                                            ),
                                            BoxShadow(
                                              color: primaryRed.withValues(alpha: 0.4),
                                              blurRadius: 20,
                                              spreadRadius: -3,
                                            ),
                                            BoxShadow(
                                              color: Colors.white.withValues(alpha: 0.05),
                                              blurRadius: 15,
                                              spreadRadius: -5,
                                            ),
                                          ]
                                        : [
                                            BoxShadow(
                                              color: primaryRed.withValues(alpha: 0.25),
                                              blurRadius: 15,
                                              spreadRadius: -2,
                                            ),
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.3),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Colors.white.withValues(alpha: 0.2),
                                              Colors.white.withValues(alpha: 0.12),
                                              Colors.white.withValues(alpha: 0.08),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.25),
                                            width: 1.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.3),
                                              blurRadius: 12,
                                              offset: const Offset(0, 4),
                                            ),
                                            BoxShadow(
                                              color: Colors.white.withValues(alpha: 0.1),
                                              blurRadius: 8,
                                              spreadRadius: -2,
                                            ),
                                          ],
                                        ),
                                        child: Image.asset(
                                          'assets/images/logo-header.png',
                                          height: isMobile ? 30 : 38,
                                        ),
                                      ),
                                      SizedBox(width: isMobile ? 10 : 14),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'SDCA Virtual Assistant',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: isMobile ? 16 : 22,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'St. Dominic College of Asia',
                                              style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: isMobile ? 11 : 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Chat area with enhanced background
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: RadialGradient(
                                        center: Alignment.topCenter,
                                        radius: 1.2,
                                        colors: [
                                          const Color(0xFF1A1016),
                                          const Color(0xFF151016),
                                          const Color(0xFF121016),
                                        ],
                                      ),
                                    ),
                                    child: ListView.builder(
                                      controller: _scroll,
                                      padding: EdgeInsets.fromLTRB(
                                        isMobile ? 12 : 24,
                                        isMobile ? 12 : 24,
                                        isMobile ? 12 : 24,
                                        12,
                                      ),
                                      itemCount: _messages.length,
                                      itemBuilder: (context, i) {
                                        final m = _messages[i];
                                        final isUser = m.fromUser;
                                        return Align(
                                          alignment: isUser
                                              ? Alignment.centerRight
                                              : Alignment.centerLeft,
                                          child: _ChatBubble(
                                            message: m,
                                            onQuickTap: _handleQuickAction,
                                            onFeedback: (inquiryId) => sendFeedback(inquiryId),
                                          ),
                                        ).animate(key: ValueKey('message_$i'))
                                            .fadeIn(
                                              duration: 300.ms,
                                              curve: Curves.easeOut,
                                            )
                                            .slideX(
                                              begin: isUser ? 0.3 : -0.3,
                                              end: 0,
                                              duration: 400.ms,
                                              curve: Curves.easeOutCubic,
                                            )
                                            .scale(
                                              begin: const Offset(0.8, 0.8),
                                              end: const Offset(1, 1),
                                              duration: 400.ms,
                                              curve: Curves.elasticOut,
                                            )
                                            .moveY(
                                              begin: 10,
                                              end: 0,
                                              duration: 400.ms,
                                              curve: Curves.easeOutCubic,
                                            );
                                      },
                                    ),
                                  ),
                                ),

                                // Enhanced input bar
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        const Color(0xFF2A1718),
                                        const Color(0xFF251618),
                                        const Color(0xFF1F1314),
                                      ],
                                    ),
                                    border: Border(
                                      top: BorderSide(
                                        color: Colors.white.withValues(alpha: 0.08),
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  padding: EdgeInsets.all(isMobile ? 16 : 20),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                const Color(0xFF2B2021),
                                                const Color(0xFF322528),
                                                const Color(0xFF352628),
                                                const Color(0xFF2F2526),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: Colors.white.withValues(alpha: 0.15),
                                              width: 1.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.5),
                                                blurRadius: 16,
                                                offset: const Offset(0, 6),
                                              ),
                                              BoxShadow(
                                                color: Colors.white.withValues(alpha: 0.08),
                                                blurRadius: 10,
                                                spreadRadius: -3,
                                              ),
                                              BoxShadow(
                                                color: const Color(0xFFB71C1C).withValues(alpha: 0.1),
                                                blurRadius: 8,
                                                spreadRadius: -5,
                                              ),
                                            ],
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: isMobile ? 18 : 22,
                                          ),
                                          height: isMobile ? 54 : 58,
                                          alignment: Alignment.center,
                                          child: TextField(
                                            controller: _controller,
                                            onSubmitted: _sendUserMessage,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400,
                                              decoration: TextDecoration.none,
                                            ),
                                            decoration: InputDecoration(
                                              hintText: 'Ask me anything about SDCA...',
                                              hintStyle: TextStyle(
                                                color: Colors.white.withValues(alpha: 0.55),
                                                fontSize: 15,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              errorBorder: InputBorder.none,
                                              disabledBorder: InputBorder.none,
                                              contentPadding: EdgeInsets.zero,
                                              filled: false,
                                            ),
                                            cursorColor: const Color(0xFFB71C1C),
                                            cursorWidth: 2,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: isMobile ? 12 : 16),
                                      _SendButton(
                                        onPressed: () => _sendUserMessage(_controller.text),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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

/// ---------------------------------------------------------------------------
/// MESSAGE MODELS + UI
/// ---------------------------------------------------------------------------

class _ChatMessage {
  final bool fromUser;
  final String? text;
  final List<_QuickButton> buttons;
  final String? followUp;
  final bool isTyping;
  final String? webViewType;
  final String? inquiryId;
  const _ChatMessage({
    required this.fromUser,
    this.text,
    this.buttons = const [],
    this.followUp,
    this.isTyping = false,
    this.webViewType,
    this.inquiryId,
  });
}

class _AssistantResponse {
  final String reply;
  final List<_QuickButton> buttons;
  final String? followUp;
  const _AssistantResponse({
    required this.reply,
    this.buttons = const [],
    this.followUp,
  });
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.onQuickTap, required this.onFeedback});
  final _ChatMessage message;
  final void Function(String action) onQuickTap;
  final void Function(String inquiryId) onFeedback;

  @override
  Widget build(BuildContext context) {
    const primaryRed = Color(0xFFB71C1C);
    final isUser = message.fromUser;
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 620;

    return Container(
      margin: EdgeInsets.symmetric(vertical: isMobile ? 6 : 8),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser)
            Container(
              width: isMobile ? 38 : 42,
              height: isMobile ? 38 : 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFE53935),
                    Color(0xFFD32F2F),
                    primaryRed,
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryRed.withValues(alpha: 0.5),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.1),
                    blurRadius: 8,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Icon(
                Icons.school,
                color: Colors.white,
                size: isMobile ? 21 : 23,
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms, curve: Curves.easeOut)
                .scale(
                  begin: const Offset(0, 0),
                  end: const Offset(1, 1),
                  duration: 400.ms,
                  curve: Curves.elasticOut,
                )
                .rotate(
                  begin: -0.1,
                  end: 0,
                  duration: 400.ms,
                  curve: Curves.easeOutCubic,
                ),
          if (!isUser) SizedBox(width: isMobile ? 8 : 10),
          Flexible(
            child: Container(
              decoration: BoxDecoration(
                gradient: message.isTyping
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF1E1C25),
                          const Color(0xFF252230),
                          const Color(0xFF1F1D26),
                        ],
                      )
                    : isUser
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFFA01515),
                              const Color(0xFF9E1515),
                              const Color(0xFF7E1111),
                            ],
                          )
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF2A2632),
                              const Color(0xFF252230),
                              const Color(0xFF1E1C25),
                            ],
                          ),
                borderRadius: BorderRadius.circular(isMobile ? 18 : 22),
                border: Border.all(
                  color: isUser
                      ? Colors.red.withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.15),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isUser
                        ? Colors.red.withValues(alpha: 0.3)
                        : Colors.black.withValues(alpha: 0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  if (isUser)
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.08),
                      blurRadius: 10,
                      spreadRadius: -2,
                    ),
                  if (!isUser)
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.05),
                      blurRadius: 8,
                      spreadRadius: -3,
                    ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(
                isMobile ? 12 : 16,
                isMobile ? 10 : 14,
                isMobile ? 12 : 16,
                isMobile ? 10 : 14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.isTyping) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        _Dot(),
                        SizedBox(width: 4),
                        _Dot(delayMs: 150),
                        SizedBox(width: 4),
                        _Dot(delayMs: 300),
                      ],
                    ),
                  ] else if (message.text != null) ...[
                    Text(
                      message.text!,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 14 : 15,
                        height: 1.5,
                      ),
                    ),
                  ],

                  if (!message.fromUser && message.inquiryId != null) ...[
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => onFeedback(message.inquiryId!),
                        icon: const Icon(Icons.star_border, color: Colors.amber),
                        label: const Text(
                          "Rate Response",
                          style: TextStyle(color: Colors.amber),
                        ),
                      ),
                    ),
                  ],
                  if (!kIsWeb && message.webViewType == 'map') ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.orange.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.orange,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Map is only available on web preview.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (kIsWeb && message.webViewType == 'map') ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        height: isMobile ? 250 : 300,
                        width: double.infinity,
                        child: _WebMapView(),
                      ),
                    ),
                  ],
                  if (message.buttons.isNotEmpty) ...[
                    SizedBox(height: isMobile ? 10 : 12),
                    Wrap(
                      spacing: isMobile ? 6 : 10,
                      runSpacing: isMobile ? 6 : 10,
                      children: [
                        for (int index = 0; index < message.buttons.length; index++)
                          _PrimaryPill(
                            label: message.buttons[index].label,
                            icon: message.buttons[index].icon,
                            onTap: () => onQuickTap(message.buttons[index].action),
                          )
                              .animate()
                              .fadeIn(
                                delay: (200 + (index * 100)).ms,
                                duration: 300.ms,
                                curve: Curves.easeOut,
                              )
                              .scale(
                                begin: const Offset(0.7, 0.7),
                                end: const Offset(1, 1),
                                delay: (200 + (index * 100)).ms,
                                duration: 400.ms,
                                curve: Curves.elasticOut,
                              )
                              .slideY(
                                begin: 0.2,
                                end: 0,
                                delay: (200 + (index * 100)).ms,
                                duration: 400.ms,
                                curve: Curves.easeOutCubic,
                              ),
                      ],
                    ),
                  ],
                  if (message.followUp != null) ...[
                    SizedBox(height: isMobile ? 8 : 10),
                    Container(
                      padding: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      child: Text(
                        message.followUp!,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontWeight: FontWeight.w600,
                          fontSize: isMobile ? 13 : 14,
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(
                          delay: 400.ms,
                          duration: 300.ms,
                          curve: Curves.easeOut,
                        )
                        .slideY(
                          begin: 0.1,
                          end: 0,
                          delay: 400.ms,
                          duration: 400.ms,
                          curve: Curves.easeOutCubic,
                        ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) SizedBox(width: isMobile ? 8 : 10),
          if (isUser)
            Container(
              width: isMobile ? 38 : 42,
              height: isMobile ? 38 : 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFF176),
                    Color(0xFFFFE57F),
                    Color(0xFFFFD700),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.1),
                    blurRadius: 8,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Icon(
                Icons.person,
                color: Colors.black87,
                size: isMobile ? 21 : 23,
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms, curve: Curves.easeOut)
                .scale(
                  begin: const Offset(0, 0),
                  end: const Offset(1, 1),
                  duration: 400.ms,
                  curve: Curves.elasticOut,
                )
                .rotate(
                  begin: 0.1,
                  end: 0,
                  duration: 400.ms,
                  curve: Curves.easeOutCubic,
                ),
        ],
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  const _Dot({this.delayMs = 0});
  final int delayMs;
  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = ((_c.value + (widget.delayMs/900)) % 1.0);
        final dy = 2.0 * (t < 0.5 ? t : 1 - t);
        return Transform.translate(
          offset: Offset(0, -dy * 4),
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(color: Colors.white70, shape: BoxShape.circle),
          ),
        );
      },
    );
  }
}

class _WebMapView extends StatefulWidget {
  @override
  State<_WebMapView> createState() => _WebMapViewState();
}

class _WebMapViewState extends State<_WebMapView> {
  static final String _viewTypeId = 'sdca-map-iframe-0';
  static bool _registered = false;

  @override
  void initState() {
    super.initState();
    try {
      if (kIsWeb && !_registered) {
        ui.platformViewRegistry.registerViewFactory(_viewTypeId, (int viewId) {
          final element = web.HTMLIFrameElement()
            ..src = 'https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d1680.742180791518!2d120.9608615876372!3d14.458723786036577!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3397cd9273416e43%3A0x96542d86e50a4106!2sSt.%20Dominic%20College%20of%20Asia!5e1!3m2!1sen!2sph!4v1760434574047!5m2!1sen!2sph'
            ..style.border = '0'
            ..style.borderRadius = '10px'
            ..width = '100%'
            ..height = '300'
            ..allowFullscreen = true
            ..referrerPolicy = 'no-referrer-when-downgrade';
          return element;
        });
        _registered = true;
      }
    } catch (e) {
      _registered = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || !_registered) return const SizedBox.shrink();
    try {
      // ignore: undefined_prefixed_name
      return HtmlElementView(viewType: _viewTypeId);
    } catch (e) {
      return const SizedBox.shrink();
    }
  }
}

/// ---------------------------------------------------------------------------
class _QuickButton {
  final String label;
  final IconData icon;
  final String action;
  const _QuickButton({required this.label, required this.icon, required this.action});
}

class _PrimaryPill extends StatefulWidget {
  const _PrimaryPill({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  State<_PrimaryPill> createState() => _PrimaryPillState();
}

class _PrimaryPillState extends State<_PrimaryPill> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 620;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12 : 14,
            vertical: isMobile ? 10 : 12,
          ),
          decoration: BoxDecoration(
            gradient: _hovered
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF9E1515),
                      const Color(0xFF8B1515),
                      const Color(0xFF6E1111),
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF3A2F32),
                      const Color(0xFF32282A),
                      const Color(0xFF2B2021),
                    ],
                  ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? Colors.red.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.12),
              width: 1.5,
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.red.withValues(alpha: 0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.1),
                      blurRadius: 8,
                      spreadRadius: -2,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                color: Colors.white,
                size: isMobile ? 16 : 18,
              ),
              SizedBox(width: isMobile ? 6 : 8),
              Text(
                widget.label,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: isMobile ? 13 : 14,
                ),
              ),
            ],
          ),
        ).animate(target: _hovered ? 1 : 0).scale(
              begin: const Offset(1, 1),
              end: const Offset(1.02, 1.02),
              duration: 120.ms,
            ),
      ),
    );
  }
}


/// ---------------------------------------------------------------------------
/// SEND BUTTON
/// ---------------------------------------------------------------------------

class _SendButton extends StatefulWidget {
  const _SendButton({required this.onPressed});
  final VoidCallback onPressed;
  @override
  State<_SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<_SendButton> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 620;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: isMobile ? 52 : 56,
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _hovered
                  ? [
                      const Color(0xFFE53935),
                      const Color(0xFFD32F2F),
                      const Color(0xFFB71C1C),
                    ]
                  : [
                      const Color(0xFFB71C1C),
                      const Color(0xFF9E1515),
                      const Color(0xFF8B0000),
                    ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: _hovered
                ? Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1,
                  )
                : null,
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.redAccent.withValues(alpha: 0.6),
                      blurRadius: 24,
                      spreadRadius: 3,
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.1),
                      blurRadius: 12,
                      spreadRadius: -2,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: const Color(0xFFB71C1C).withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: -2,
                    ),
                  ],
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Send',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: isMobile ? 14 : 15,
                ),
              ),
              SizedBox(width: isMobile ? 6 : 8),
              Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: isMobile ? 18 : 20,
              ),
            ],
          ),
        ).animate(target: _hovered ? 1 : 0).scale(
              begin: const Offset(1, 1),
              end: const Offset(1.05, 1.05),
              duration: 120.ms,
            ),
      ),
    );
  }
}