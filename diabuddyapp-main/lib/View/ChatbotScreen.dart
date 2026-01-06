import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_markdown/flutter_markdown.dart';
import '../const/AppColors.dart';
import '../const/api_constants.dart';
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Add initial bot message
    _messages.add(
      ChatMessage(
        text: "Hey! How may I help you today?",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(
        ChatMessage(
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      // Add a loading placeholder message from bot
      _messages.add(
        ChatMessage(
          text: '',
          isUser: false,
          timestamp: DateTime.now(),
          isLoading: true,
        ),
      );
      _isLoading = true;
    });
    _messageController.clear();
    _scrollToBottom();

    // Index of loading message is last
    final int loadingIndex = _messages.length - 1;

    try {
      final uri = Uri.parse(ApiConstants.chat());
      final response = await http
          .post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'query': text}),
      )
          .timeout(const Duration(seconds: 30));

      String botText;
      if (response.statusCode == 200) {
        final Map<String, dynamic> map = jsonDecode(response.body);
        // Try common keys
        botText = (map['response'] ?? map['message'] ?? map['answer'] ?? '')
            .toString();
        if (botText.isEmpty) {
          // Fallback to full body
          botText = response.body;
        }
        // If the response contains literal backslash-n sequences, replace them
        botText = botText.replaceAll(r'\n', '\n');
        // If there are escaped unicode sequences, try an extra decode safely
        try {
          final decoded = jsonDecode('"${botText.replaceAll('"', '\\"')}"');
          if (decoded is String) botText = decoded;
        } catch (_) {}
      } else {
        botText = 'Error: ${response.statusCode} ${response.reasonPhrase}';
      }

      if (!mounted) return;
      setState(() {
        // Replace loading message with bot response
        if (loadingIndex >= 0 && loadingIndex < _messages.length) {
          _messages[loadingIndex] = ChatMessage(
            text: botText,
            isUser: false,
            timestamp: DateTime.now(),
          );
        } else {
          _messages.add(
            ChatMessage(
              text: botText,
              isUser: false,
              timestamp: DateTime.now(),
            ),
          );
        }
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        final errText = 'Failed to get response. Please try again.';
        if (loadingIndex >= 0 && loadingIndex < _messages.length) {
          _messages[loadingIndex] = ChatMessage(
            text: errText,
            isUser: false,
            timestamp: DateTime.now(),
          );
        } else {
          _messages.add(
            ChatMessage(
              text: errText,
              isUser: false,
              timestamp: DateTime.now(),
            ),
          );
        }
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions using MediaQuery
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;

    // Calculate responsive values based on screen size
    final bool isSmallScreen = screenWidth < 360; // Small phones
    final bool isLargeScreen = screenWidth > 600; // Tablets and larger devices

    // Responsive padding calculations
    final double horizontalPadding = isSmallScreen ? 12.0 :
    isLargeScreen ? 24.0 : 16.0;

    // Responsive font sizes
    final double titleFontSize = isSmallScreen ? 16.0 :
    isLargeScreen ? 20.0 : 18.0;
    final double subtitleFontSize = isSmallScreen ? 10.0 :
    isLargeScreen ? 14.0 : 12.0;
    final double messageFontSize = isSmallScreen ? 14.0 :
    isLargeScreen ? 16.0 : 15.0;
    final double timestampFontSize = isSmallScreen ? 10.0 :
    isLargeScreen ? 12.0 : 11.0;

    // Responsive icon sizes
    final double appBarIconSize = isSmallScreen ? 20.0 :
    isLargeScreen ? 28.0 : 24.0;
    final double messageIconSize = isSmallScreen ? 16.0 :
    isLargeScreen ? 22.0 : 20.0;
    final double sendIconSize = isSmallScreen ? 18.0 :
    isLargeScreen ? 22.0 : 20.0;

    // Responsive spacing
    final double smallSpacing = isSmallScreen ? 8.0 : 12.0;
    final double mediumSpacing = isSmallScreen ? 8.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryNavy,
        // Use toolbarHeight for responsive app bar height
        toolbarHeight: isSmallScreen ? 56.0 :
        isLargeScreen ? 80.0 : 64.0,
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 6.0 : 8.0),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.smart_toy_rounded,
                color: AppColors.white,
                size: appBarIconSize,
              ),
            ),
            SizedBox(width: smallSpacing),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Health Assistant',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Online',
                  style: TextStyle(
                    color: AppColors.softSkyBlue,
                    fontSize: subtitleFontSize,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Chat Messages Area
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              // Use responsive padding
              padding: EdgeInsets.all(horizontalPadding),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(
                  _messages[index],
                  messageFontSize: messageFontSize,
                  timestampFontSize: timestampFontSize,
                  messageIconSize: messageIconSize,
                  mediumSpacing: mediumSpacing,
                );
              },
            ),
          ),

          // Input Area
          Container(
            // Use responsive padding
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: isSmallScreen ? 8.0 : 12.0,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkGrey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.lightGrey,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Type your message...',
                          hintStyle: TextStyle(
                            color: AppColors.mediumGrey,
                            fontSize: messageFontSize,
                          ),
                          border: InputBorder.none,
                          // Responsive content padding
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: isSmallScreen ? 16.0 : 20.0,
                            vertical: isSmallScreen ? 10.0 : 12.0,
                          ),
                        ),
                        style: TextStyle(
                          fontSize: messageFontSize,
                          color: AppColors.darkGrey,
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  SizedBox(width: smallSpacing),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      // Responsive padding for send button
                      padding: EdgeInsets.all(isSmallScreen ? 10.0 : 12.0),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryNavy.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.send_rounded,
                        color: AppColors.white,
                        size: sendIconSize,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(
      ChatMessage message, {
        required double messageFontSize,
        required double timestampFontSize,
        required double messageIconSize,
        required double mediumSpacing,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: mediumSpacing),
      child: Row(
        mainAxisAlignment:
        message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              padding: EdgeInsets.all(mediumSpacing / 2),
              decoration: BoxDecoration(
                color: AppColors.primaryNavy,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.smart_toy_rounded,
                color: AppColors.white,
                size: messageIconSize,
              ),
            ),
            SizedBox(width: mediumSpacing / 2),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: message.isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: mediumSpacing,
                    vertical: mediumSpacing / 1.33,
                  ),
                  decoration: BoxDecoration(
                    color: message.isUser
                        ? AppColors.primaryNavy
                        : AppColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(message.isUser ? 20 : 4),
                      bottomRight: Radius.circular(message.isUser ? 4 : 20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkGrey.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: message.isLoading
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.0,
                                valueColor:
                                    AlwaysStoppedAnimation(AppColors.primaryNavy),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Thinking...',
                              style: TextStyle(
                                color: AppColors.darkGrey,
                                fontSize: messageFontSize,
                              ),
                            ),
                          ],
                        )
                      : MarkdownBody(
                          data: message.text,
                          selectable: false,
                          softLineBreak: true,
                          styleSheet: MarkdownStyleSheet.fromTheme(
                            Theme.of(context),
                          ).copyWith(
                            p: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontSize: messageFontSize,
                                  height: 1.4,
                                  color: message.isUser ? AppColors.white : AppColors.darkGrey,
                                ),
                            strong: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontSize: messageFontSize,
                                  fontWeight: FontWeight.w700,
                                  color: message.isUser ? AppColors.white : AppColors.darkGrey,
                                ),
                          ),
                        ),
                ),
                SizedBox(height: mediumSpacing / 4),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: mediumSpacing / 4),
                  child: Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      color: AppColors.mediumGrey,
                      fontSize: timestampFontSize,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (message.isUser) ...[
            SizedBox(width: mediumSpacing / 2),
            Container(
              padding: EdgeInsets.all(mediumSpacing / 2),
              decoration: BoxDecoration(
                color: AppColors.primarySkyBlue,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_rounded,
                color: AppColors.white,
                size: messageIconSize,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

// Chat Message Model
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isLoading;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isLoading = false,
  });
}