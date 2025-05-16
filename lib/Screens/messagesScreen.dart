import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({Key? key}) : super(key: key);

  @override
  _MessagesScreenState createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final List<Map<String, dynamic>> _recentMessages = [
    {'name': 'Name', 'text': 'text'},
    {'name': 'Name', 'text': 'text'},
    {'name': 'Name', 'text': 'text'},
    {'name': 'Name', 'text': 'text'},
    {'name': 'Name', 'text': 'text'},
    {'name': 'Name', 'text': 'text'},
    {'name': 'Name', 'text': 'text'},
    {'name': 'Name', 'text': 'text'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Messages',
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              'Recent messages',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _recentMessages.length,
              itemBuilder: (context, index) {
                final message = _recentMessages[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey[300],
                    radius: 24,
                  ),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        message['name'],
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Color(0xFF550970),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '1',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.camera_alt_outlined, size: 20),
                        ],
                      ),
                    ],
                  ),
                  subtitle: Text(
                    message['text'],
                    style: GoogleFonts.poppins(
                      color: Colors.black54,
                    ),
                  ),
                  onTap: () {
                    // Handle chat selection
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Chat with ${message['name']} selected')),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}