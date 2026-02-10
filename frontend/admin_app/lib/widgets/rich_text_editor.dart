import 'package:flutter/material.dart';
import '../models/vendor_model.dart';
import '../theme/app_theme.dart';

class RichTextEditor extends StatefulWidget {
  final List<RichTextBlock> initialBlocks;
  final Function(List<RichTextBlock>) onChanged;
  final String label;

  const RichTextEditor({
    Key? key,
    required this.initialBlocks,
    required this.onChanged,
    this.label = 'Biography',
  }) : super(key: key);

  @override
  State<RichTextEditor> createState() => _RichTextEditorState();
}

class _RichTextEditorState extends State<RichTextEditor> {
  late List<RichTextBlock> blocks;
  late Map<int, TextEditingController> controllers;

  @override
  void initState() {
    super.initState();
    blocks = List.from(widget.initialBlocks);
    _initializeControllers();
  }

  void _initializeControllers() {
    controllers = {};
    for (int i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      final initialText =
          block.type == 'image' ? (block.imageUrl ?? '') : block.content;
      controllers[i] = TextEditingController(text: initialText);
    }
  }

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addBlock(String type) {
    setState(() {
      final newBlock = RichTextBlock(
        type: type,
        content: '',
        imageUrl: null,
      );
      blocks.add(newBlock);
      controllers[blocks.length - 1] = TextEditingController();
      _notifyChanges();
    });
  }

  void _removeBlock(int index) {
    setState(() {
      controllers[index]?.dispose();
      blocks.removeAt(index);
      _reinitializeControllers();
      _notifyChanges();
    });
  }

  void _moveBlockUp(int index) {
    if (index > 0) {
      setState(() {
        final temp = blocks[index];
        blocks[index] = blocks[index - 1];
        blocks[index - 1] = temp;
        _reinitializeControllers();
        _notifyChanges();
      });
    }
  }

  void _moveBlockDown(int index) {
    if (index < blocks.length - 1) {
      setState(() {
        final temp = blocks[index];
        blocks[index] = blocks[index + 1];
        blocks[index + 1] = temp;
        _reinitializeControllers();
        _notifyChanges();
      });
    }
  }

  void _updateBlockContent(int index, String content) {
    setState(() {
      blocks[index] = blocks[index].copyWith(content: content);
      _notifyChanges();
    });
  }

  void _updateBlockImageUrl(int index, String imageUrl) {
    setState(() {
      blocks[index] = blocks[index].copyWith(imageUrl: imageUrl);
      _notifyChanges();
    });
  }

  void _reinitializeControllers() {
    // Dispose all old controllers safely
    final oldControllers = controllers.values.toList();
    controllers.clear();
    for (var controller in oldControllers) {
      controller.dispose();
    }
    // Create new controllers for current blocks
    for (int i = 0; i < blocks.length; i++) {
      controllers[i] = TextEditingController(text: blocks[i].content);
    }
  }

  void _notifyChanges() {
    widget.onChanged(blocks);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTypography.titleMedium,
        ),
        SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              // Add block buttons
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildAddBlockButton('paragraph', Icons.notes, 'Paragraph'),
                    _buildAddBlockButton('heading', Icons.title, 'Heading'),
                    _buildAddBlockButton('image', Icons.image, 'Image'),
                    _buildAddBlockButton('divider', Icons.remove, 'Divider'),
                  ],
                ),
              ),
              // Blocks list
              if (blocks.isEmpty)
                Container(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.edit_note,
                        size: 48,
                        color: Colors.grey.shade300,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No content blocks yet',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Click above to add your first block',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: blocks.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 0, color: Colors.grey.shade200),
                  itemBuilder: (context, index) {
                    final block = blocks[index];
                    return _buildBlockEditor(index, block);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddBlockButton(
    String type,
    IconData icon,
    String label,
  ) {
    return OutlinedButton.icon(
      onPressed: () => _addBlock(type),
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildBlockEditor(int index, RichTextBlock block) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Chip(
                label: Text(
                  block.type.toUpperCase(),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                backgroundColor: AppColors.primary.withOpacity(0.1),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_upward),
                    onPressed: index > 0 ? () => _moveBlockUp(index) : null,
                    iconSize: 18,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                  IconButton(
                    icon: Icon(Icons.arrow_downward),
                    onPressed: index < blocks.length - 1
                        ? () => _moveBlockDown(index)
                        : null,
                    iconSize: 18,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeBlock(index),
                    iconSize: 18,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),
          if (block.type == 'paragraph' || block.type == 'heading')
            TextField(
              controller: controllers[index],
              onChanged: (value) => _updateBlockContent(index, value),
              decoration: InputDecoration(
                hintText: block.type == 'heading'
                    ? 'Enter heading...'
                    : 'Enter paragraph text...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: EdgeInsets.all(12),
              ),
              maxLines: block.type == 'heading' ? 2 : 4,
              style: block.type == 'heading'
                  ? AppTypography.titleSmall
                  : AppTypography.bodyMedium,
            )
          else if (block.type == 'image')
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controllers[index],
                  onChanged: (value) => _updateBlockImageUrl(index, value),
                  decoration: InputDecoration(
                    hintText: 'Enter image URL or /uploads/path',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: EdgeInsets.all(12),
                  ),
                ),
                if (block.imageUrl != null && block.imageUrl!.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          block.imageUrl!.startsWith('http')
                              ? block.imageUrl!
                              : 'http://127.0.0.1:8081${block.imageUrl}',
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 200,
                              color: Colors.grey.shade200,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.broken_image,
                                        color: Colors.grey.shade400),
                                    SizedBox(height: 8),
                                    Text('Image not found',
                                        style: TextStyle(
                                            color: Colors.grey.shade600)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            )
          else if (block.type == 'divider')
            Container(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Divider(),
                  SizedBox(height: 8),
                  Text(
                    'Divider - no additional content needed',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
