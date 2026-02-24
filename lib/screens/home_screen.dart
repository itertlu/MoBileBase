import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/note.dart';
import '../services/storage_service.dart';
import '../widgets/note_card.dart';
import 'note_editor.dart';

class HomeScreen extends StatefulWidget {
  final String studentName;
  final String studentId;

  const HomeScreen({
    Key? key,
    required this.studentName,
    required this.studentId,
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> _notes = [];
  List<Note> _filtered = [];
  bool _loading = true;
  final _searchCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNotes();
    _searchCtl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchCtl.removeListener(_onSearchChanged);
    _searchCtl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final q = _searchCtl.text.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtered = List.from(_notes);
      } else {
        _filtered = _notes
            .where((n) => n.title.toLowerCase().contains(q))
            .toList();
      }
    });
  }

  Future<void> _loadNotes() async {
    setState(() => _loading = true);
    final notes = await StorageService.instance.loadNotes();
    setState(() {
      _notes = notes;
      _filtered = List.from(_notes);
      _loading = false;
    });
  }

  Future<void> _openEditor({Note? note}) async {
    final res = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => NoteEditor(note: note)));
    if (res == true) {
      await _loadNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = 'Smart Note - ${widget.studentName} - ${widget.studentId}';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtl,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Tìm kiếm theo tiêu đề...',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.note_alt,
                          size: 120,
                          color: Colors.grey.withOpacity(0.2),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Bạn chưa có ghi chú nào, hãy tạo mới nhé!',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: MasonryGridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      itemCount: _filtered.length,
                      itemBuilder: (context, index) {
                        final note = _filtered[index];
                        return Dismissible(
                          key: Key(note.id),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (direction) async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                title: const Text('Xác nhận'),
                                content: const Text(
                                  'Bạn có chắc chắn muốn xóa ghi chú này không?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(c).pop(false),
                                    child: const Text('Hủy'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(c).pop(true),
                                    child: const Text('OK'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await StorageService.instance.deleteNote(note.id);
                              return true;
                            }
                            return false;
                          },
                          onDismissed: (direction) {
                            setState(() {
                              _notes.removeWhere((n) => n.id == note.id);
                              _filtered.removeWhere((n) => n.id == note.id);
                            });
                          },
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 16),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          child: GestureDetector(
                            onTap: () => _openEditor(note: note),
                            child: NoteCard(note: note),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openEditor,
        child: const Icon(Icons.add),
      ),
    );
  }
}
