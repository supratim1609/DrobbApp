import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatScreen extends StatefulWidget {
  final String name;

  const ChatScreen({Key? key, required this.name}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> messages = [
    {'text': 'Hi', 'isMe': false, 'time': '1:52 pm'},
    {
      'text': 'Are you free for a short meet at 2 pm ?',
      'isMe': false,
      'time': '1:52 pm'
    },
    {'text': 'No', 'isMe': true, 'time': '1:53 pm', 'isRead': true},
    {
      'text': 'I have got some work. Can we do it at 8 ?',
      'isMe': true,
      'time': '1:53 pm',
      'isRead': true
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          widget.name,
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.0,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Mon, 27 Jan 2025',
              style: GoogleFonts.montserrat(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                return Align(
                  alignment: message['isMe']
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: message['isMe'] 
                        ? CrossAxisAlignment.end 
                        : CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(
                          top: 8.0,
                          bottom: 2.0,
                          left: message['isMe'] ? 80.0 : 0.0,
                          right: message['isMe'] ? 0.0 : 80.0,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 10.0,
                        ),
                        decoration: BoxDecoration(
                          color: message['isMe']
                              ? Color(0xFF550970)
                              : Colors.grey[200],
                          borderRadius: BorderRadius.circular(8), // Less curved corners
                          border: message['isMe'] ? null : Border.all(color: Colors.grey[300]!, width: 0.5),
                        ),
                        child: Text(
                          message['text'],
                          style: GoogleFonts.montserrat(
                            color: message['isMe'] ? Colors.white : Colors.black,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          right: message['isMe'] ? 8.0 : 0,
                          left: message['isMe'] ? 0 : 8.0,
                          bottom: 8.0,
                          top: 2.0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              message['time'],
                              style: GoogleFonts.montserrat(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                            if (message['isMe']) ...[  
                              SizedBox(width: 4),
                              message['isRead'] == true
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.check,
                                            size: 12,
                                            color: Colors.grey[600],
                                          ),
                                          Icon(
                                            Icons.check,
                                            size: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ],
                                      ),
                                      Text(
                                        'Read',
                                        style: GoogleFonts.montserrat(
                                          color: Colors.grey[600],
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check,
                                        size: 12,
                                        color: Colors.grey[600],
                                      ),
                                      Text(
                                        'Unread',
                                        style: GoogleFonts.montserrat(
                                          color: Colors.grey[600],
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey[200]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              hintText: 'Type a message...',
                              hintStyle: GoogleFonts.montserrat(
                                color: Colors.grey[500],
                              ),
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.attach_file,
                              color: Colors.grey[600], size: 20),
                          onPressed: () {
                            // Handle attachment
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.camera_alt,
                              color: Colors.grey[600], size: 20),
                          onPressed: () {
                            // Handle camera
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Color(0xFF550970),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: () {
                      if (_messageController.text.isNotEmpty) {
                        setState(() {
                          messages.add({
                            'text': _messageController.text,
                            'isMe': true,
                            'time':
                                '${DateTime.now().hour}:${DateTime.now().minute}',
                            'isRead': false,
                          });
                          _messageController.clear();
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
