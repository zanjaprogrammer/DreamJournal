import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/dream_entry.dart';
import '../providers/dream_provider.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late DateTime _selectedDate;
  List<String> _tags = [];
  bool _isLucid = false;
  final TextEditingController _tagController = TextEditingController();
  
  DreamEntry? _existingDream;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check if arguments were passed for editing
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is DreamEntry) {
      _existingDream = args;
      _titleController = TextEditingController(text: _existingDream!.title);
      _descriptionController = TextEditingController(text: _existingDream!.description);
      _selectedDate = _existingDream!.date;
      _tags = List.from(_existingDream!.tags);
      _isLucid = _existingDream!.isLucid;
    } else {
      _titleController = TextEditingController();
      _descriptionController = TextEditingController();
      _selectedDate = DateTime.now();
      _isLucid = false;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      final title = _titleController.text;
      final description = _descriptionController.text;

      if (_existingDream != null) {
        // Update existing
        final updatedDream = DreamEntry(
          id: _existingDream!.id,
          title: title,
          description: description,
          date: _selectedDate,
          tags: _tags,
          isLucid: _isLucid,
        );
        Provider.of<DreamProvider>(context, listen: false)
            .updateDream(updatedDream);
      } else {
        // Create new
        final newDream = DreamEntry(
          title: title,
          description: description,
          date: _selectedDate,
          tags: _tags,
          isLucid: _isLucid,
        );
        Provider.of<DreamProvider>(context, listen: false).addDream(newDream);
      }

      Navigator.pop(context);
    }
  }

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF9D4EDD),
              onPrimary: Colors.white,
              surface: Color(0xFF1E1A24),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF1E1A24),
          ),
          child: child!,
        );
      },
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() {
        _selectedDate = pickedDate;
      });
    });
  }

  void _addTag() {
    if (_tagController.text.isNotEmpty) {
      setState(() {
        _tags.add(_tagController.text.trim());
        _tagController.clear();
      });
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
      prefixIcon: Icon(icon, color: const Color(0xFFE0AAFF)),
      filled: true,
      fillColor: Colors.white.withOpacity(0.08),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF9D4EDD), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          _existingDream != null ? 'Edit Mimpi' : 'Catat Mimpi Baru',
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveForm,
          )
        ],
      ),
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2E0249), // Deep purple
              Color(0xFF000000), // Black
            ],
          ),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.only(top: 100, left: 16, right: 16, bottom: 40),
            children: [
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('Judul Mimpi', Icons.title),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: _presentDatePicker,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: _inputDecoration('Tanggal Mimpi', Icons.calendar_month),
                  child: Text(
                    DateFormat('EEEE, d MMMM yyyy').format(_selectedDate),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descriptionController,
                style: const TextStyle(color: Colors.white, height: 1.5),
                decoration: _inputDecoration(
                  'Ceritakan detail mimpimu...',
                  Icons.edit_note,
                ).copyWith(
                  alignLabelWithHint: true,
                  contentPadding: const EdgeInsets.all(20),
                ),
                maxLines: 8,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Isi mimpi tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tagController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration(
                        'Tambah Tag (opsional)',
                        Icons.tag,
                      ).copyWith(hintText: 'Misal: buruk, lucis, terbang'),
                      onSubmitted: (_) => _addTag(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: _addTag,
                    icon: const Icon(Icons.add_circle,
                        size: 40, color: Color(0xFF9D4EDD)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Lucid Dream?',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Tandai jika Anda sadar sedang bermimpi',
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
                ),
                value: _isLucid,
                activeColor: const Color(0xFFE0AAFF),
                trackColor: MaterialStateProperty.all(const Color(0xFF9D4EDD).withOpacity(0.5)),
                onChanged: (bool value) {
                  setState(() {
                    _isLucid = value;
                  });
                },
              ),
              if (_tags.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _tags
                      .map((tag) => Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF9D4EDD).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFF9D4EDD)),
                            ),
                            padding: const EdgeInsets.only(left: 12, right: 4, top: 4, bottom: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  tag,
                                  style: const TextStyle(color: Color(0xFFE0AAFF)),
                                ),
                                IconButton(
                                  iconSize: 18,
                                  constraints: const BoxConstraints(),
                                  padding: const EdgeInsets.all(4),
                                  icon: const Icon(Icons.close, color: Color(0xFFE0AAFF)),
                                  onPressed: () {
                                    setState(() {
                                      _tags.remove(tag);
                                    });
                                  },
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _saveForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9D4EDD),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  shadowColor: const Color(0xFF9D4EDD).withOpacity(0.5),
                  elevation: 8,
                ),
                child: const Text(
                  'Simpan Jurnal',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
