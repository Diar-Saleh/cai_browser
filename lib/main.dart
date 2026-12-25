import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:disable_web_context_menu/disable_web_context_menu.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chats',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.greenAccent),
      ),
      home: const MyHomePage(title: 'Chat List'),
    );
  }
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.text,
    required this.time,
  });

  final String text;
  final String time;

  @override
  Widget build(BuildContext context) {
    final timestamp = DateTime.parse(time);
    return Align(
      alignment:Alignment.centerLeft,
      child: DisableWebContextMenu(
        child: Row(
          children: [Container(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.75,
            ),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: Text(
              text,
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
              ),
            ),
          ),
            Align(
              alignment: Alignment.centerRight,
              child: Column(
                children: [
                  Text('${timestamp.toLocal().year}-${timestamp.toLocal().month}-${timestamp.toLocal().day}'),
                  Text('${timestamp.toLocal().hour}:${timestamp.toLocal().minute}')
                ],
              ),
            )
          ]
        ),
      ),
    );
  }
}

// ignore: must_be_immutable
class Conversation extends StatelessWidget {
  Conversation({
    super.key,
    required this.chatID,
    required this.onTap,
    required this.onLongPress,
    required this.onSecondaryTap,
    required this.chatNum,
    this.name = ""
  });

  int chatNum;
  late final String chatID;
  late final VoidCallback? onTap;
  late final void Function(int chatNum) onLongPress;
  late final void Function(int chatNum) onSecondaryTap;
  String name;


  @override
  Widget build(BuildContext context) {
    List<Align> col = [
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          chatID,
          style: TextStyle(
            color: name==""? Colors.black : Colors.blueGrey,
            fontSize: name==""? 24 : 12,
            fontFamily: "Arial",
            fontWeight: FontWeight(50),
          ),
        ),
      )
    ];
    if(name != "") {
      col.add(Align(
        alignment: Alignment.centerLeft,
        child:Text(
          name,
          style: TextStyle(
            color: Colors.black,
            fontSize: 24 ,
            fontFamily: "Arial",
            fontWeight: FontWeight(50),
          ),
        )
      ));
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: MouseRegion(
        onEnter: (_) {
          if (kIsWeb) BrowserContextMenu.disableContextMenu();
        },
        onExit: (_) {
          if (kIsWeb) BrowserContextMenu.enableContextMenu();
        },
        child: GestureDetector(
          onLongPress: () => onLongPress.call(chatNum),
          onSecondaryTap: () => onSecondaryTap.call(chatNum),
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 30),
            constraints: BoxConstraints(
              minWidth: MediaQuery.sizeOf(context).width * 0.75 ,
            ),
            decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(2),
              topRight: const Radius.circular(2),
              bottomLeft: Radius.circular( 2),
              bottomRight: Radius.circular( 2),
            ),
          ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
              children: col,
              )
            )
          ),
        ),
      ),
    );
  }

}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _ChatPage extends StatelessWidget {

  final String chatID;
  final List<MessageBubble> messages;
  final String? chatName;

  const _ChatPage({
    required this.chatID,
    required this.messages,
    this.chatName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(chatName==""? chatID : chatName!),
      ),
      body: ListView(
        padding: const EdgeInsets.all(4),
        children: messages,
      ),
    );
  }
}

class _MyHomePageState extends State<MyHomePage> {

  PlatformFile? pickedFile;

  List<dynamic> data = [];

  var _rebuildVersion = 0;

  List<Conversation> chats = [];

  final prefs = SharedPreferencesAsync();

  Future<void> saveChats() async {
    List<Conversation> temp = [];
    for(int i = 0; i < chats.length; i++) {
      if("" != chats[i].name) temp.add(chats[i]);
    }
    final encoded = jsonEncode(
      temp.map((chat) => {
        'chat_id': chat.chatID,
        'name': chat.name,
      }).toList(),
    );
    await prefs.setString('chats', encoded);
  }

  int findInChats(String iD, List<Conversation> chatList) {
    for(int i = 0; i<chatList.length; ++i) {
      if(iD == chatList[i].chatID) return i;
    }
    return -1;
  }

  Future<List<Conversation>> findChats() async {
    List<Conversation> tempChat = [];
    final file = pickedFile;
    if(file == null) return [];
    data = jsonDecode(utf8.decode(await file.readAsBytes()));
    int i = 0;
    for (final item in data) {
      if (-1 == findInChats(item['chat_id'], tempChat)) {
        tempChat.add(Conversation(chatID: item['chat_id'],
            chatNum: i++,
            onSecondaryTap: (chatNum) {
              _changeName(chatNum);
            },
            onLongPress: (chatNum){
              _changeName(chatNum);
            },
            onTap: (){
              _openChat(item['chat_id']);
            }
        ));
      }
    }
    return tempChat;
  }

  void _openChat(String chatID){
    List<int> chatMessages = [];
    int i = 0;
    for(final item in data){
      if(item['chat_id'] == chatID) {
        chatMessages.add(i);
      }
      ++i;
    }
    chatMessages.sort((a, b) => data[a]['create_time'].compareTo(data[b]['create_time']));
    List<MessageBubble> messageBubbles = [];
    for(final item in chatMessages){
      messageBubbles.add(MessageBubble(text: data[item]['raw_content'] , time: data[item]['create_time']));
    }
    i = findInChats(chatID, chats);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _ChatPage(chatID: chatID, messages: messageBubbles, chatName: chats[i].name,),
      ),
    );
  }

  void _changeName(int i) {
    final TextEditingController controller = TextEditingController();
    controller.text = chats[i].name;
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Rename Chat"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                TextField(
                  onSubmitted: (value){
                    Navigator.pop(context);
                    setState(() {
                      chats[i].name = value;
                      _rebuildVersion++;
                    });
                    saveChats();
                  },
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(hintText: 'Enter Chat Name'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  chats[i].name = controller.text;
                  _rebuildVersion++;
                });
                saveChats();
              },
              child: const Text("Confirm"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openFile() async {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Upload file"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Select a JSON file"),
                const SizedBox(height: 16),
                if(pickedFile != null)
                  Text("Selected: ${pickedFile!.name}", style: const TextStyle(fontWeight: FontWeight.bold)),
                ElevatedButton(
                  onPressed: () async {
                    final result = await FilePicker.pickFile(
                      type: FileType.custom,
                      allowedExtensions: ['json'],
                    );

                    if (result != null) {
                      setDialogState(() => pickedFile = result);
                    } else {
                      // user canceled
                    }
                  },
                  child: const Text("Pick File"),
                ),

              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: pickedFile == null ? null : () async {
                ScaffoldMessenger.of(context);
                Navigator.pop(context);
                List<Conversation> tempChats = await findChats();
                setState(() {
                  chats = tempChats;
                  loadChats();
                });
              },
              child: const Text("Open"),
            ),
          ],
        ),
      ),
    );
  }

  void rebuildAllChildren(BuildContext context) {
    void rebuild(Element el) {
      el.markNeedsBuild();
      el.visitChildren(rebuild);
    }
    (context as Element).visitChildren(rebuild);
  }

  Future<void> loadChats() async {
    final encoded = await prefs.getString('chats');
    if (encoded == null) return;

    final decoded = jsonDecode(encoded) as List<dynamic>;

    if (!mounted) return;

    int i = 0;
    setState(() {
      for(final item in decoded){
        i = findInChats(item['chat_id'], chats);
        if(i == -1) continue;
        chats[i].name = item['name'];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: ListView(
        key: ValueKey(_rebuildVersion),
        padding: const EdgeInsets.all(4),
        children: chats,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openFile,
        child: const Icon(Icons.add),
      ),
    );
  }
}
