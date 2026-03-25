import 'package:flutter/material.dart';
import 'package:notes_app/database/notes_database.dart';
import 'package:notes_app/screens/note_card.dart';
import 'package:notes_app/screens/note_dialog.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Map<String, dynamic>> notes = [];

  @override
  void initState() {
    super.initState();
    fetchNotes();
  }

  Future<void> fetchNotes() async {
    final fetchedNotes = await NotesDatabase.instance.getNotes();
    setState(() {
      notes = fetchedNotes;
    });
  }

  final List<Color> noteColors = [
    const Color(0xFFFFF9C4), // soft yellow
    const Color(0xFFFFF176), // light yellow
    const Color(0xFFFFE082), // pastel amber
    const Color(0xFFFFCC80), // soft orange
    const Color(0xFFFFAB91), // light peach
    const Color(0xFFC8E6C9), // soft green
    const Color(0xFFA5D6A7), // minty green
    const Color(0xFF81D4FA), // soft sky blue
    const Color(0xFF4FC3F7), // pastel cyan
    const Color(0xFF64B5F6), // light blue
    const Color(0xFFB39DDB), // soft lavender
    const Color(0xFFCE93D8), // pastel purple
    const Color(0xFFE0E0E0), // light gray
    const Color(0xFFBDBDBD), // neutral gray
    const Color(0xFFFFE0B2), // light peachy-orange
    const Color(0xFFFFF59D), // soft buttery yellow
  ];

  void showNoteDialog({
    int? id,
    String? title,
    String? content,
    int colorIndex = 0,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return NoteDialog(
          noteId: id,
          title: title,
          content: content,
          colorIndex: colorIndex,
          noteColors: noteColors,
          onNoteSaved: (newTitle, newDescription,currentDate, selectedColorIndex) async {
            if (id == null) {
              await NotesDatabase.instance.addNote(
                  newTitle, newDescription,currentDate, selectedColorIndex);
            } else {
              await NotesDatabase.instance.updateNote(
                  newTitle, newDescription,currentDate, selectedColorIndex,id);
            }
            fetchNotes();

            Navigator.pop(dialogContext);
            fetchNotes();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Notes',
          style: TextStyle(
            color: Colors.black,
            fontSize: 28,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          showNoteDialog();
        },
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Colors.black87),
      ),
      body: notes.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notes_outlined, size: 80, color: Colors.grey[600]),
            const SizedBox(height: 20),
            Text(
              'No notes found',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
            )
          ],
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final note = notes[index];

            return NoteCard(
                note: note,
                onDelete: () async{
                  await NotesDatabase.instance.deleteNote(note['id']);
                  fetchNotes();
                },
                onTap: () {
                  showNoteDialog(
                    id: note['id'],
                    title: note['title'],
                    content: note['description'],
                    colorIndex: note['color']);
                },
                noteColors: noteColors
            );
          },),
      ),
    );
  }
}
