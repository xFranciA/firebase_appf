import 'package:firebase_app/login.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_config.dart';
import 'firestone_service.dart';
import 'login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseConfig);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notas con Firebase',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home: LoginPage(),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _category = TextEditingController();
  final FirestoneService _service = FirestoneService();

  Future<void> _addNote() async {
    final text = _controller.text.trim();
    final categoria = _category.text;
    if (text.isEmpty || categoria.isEmpty) return;
    await _service.addNote(text, categoria);
    _category.clear();
    _controller.clear();
  }

  Future<void> _editNote(String id, String oldText, String oldcategory) async {
    final ctrl = TextEditingController(text: oldText);
    final categoryCtrl = TextEditingController(text: oldcategory);

    final newText = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Editar nota'),
        content: Column(
        children:[
          TextField(controller: ctrl),
          TextField(controller: categoryCtrl, decoration: const InputDecoration(hintText: 'Categoría'),),
        ]
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, {ctrl.text.trim(), categoryCtrl.text.trim()}), child: const Text('Guardar')),
        ],
      ),
    );
    if (newText == null || newText.isEmpty) return;
    await _service.updatedNote(id, newText['text']!, newText['category']!);
  }

  Future<void> _deleteNote(String id) async {
    await _service.deleteNote(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notas con Firebase')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Escribe una nota...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addNote(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child:TextField(
                  controller: _category,
                  decoration: const InputDecoration(
                    hintText: 'Categoría',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _addNote(),
                ),
                ),
                const SizedBox(width: 8),
                
                ElevatedButton(onPressed: _addNote, child: const Text('Agregar')),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _service.getNotesStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final notes = snapshot.data!.docs;
                if (notes.isEmpty) return const Center(child: Text('Sin notas aún'));return
                
                ListView.builder(
                  itemCount: notes.length,
                  itemBuilder: (context, i) {
                    final doc = notes[i];
                    final text = doc['text'];
                    final category = doc['category'];
                    final Timestamp timestamp = (doc['createdAt']);
                    final date =timestamp.toDate();
                    final formattedDate = '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
                    
                    return ListTile(
                      title: Text(text),
                      subtitle: Text('Categoría: $category | Creado el: $formattedDate'),
                      onTap: () => _editNote(doc.id, text, category),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteNote(doc.id),
                      ),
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