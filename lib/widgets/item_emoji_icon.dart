import 'package:flutter/material.dart';
import 'package:home_management_app/core/utils/item_emoji.dart';

/// Displays an emoji icon matching the item's name and category.
/// Used as placeholder when an item has no individual photo.
class ItemEmojiIcon extends StatelessWidget {
  final String name;
  final String category;
  final double size;

  const ItemEmojiIcon({
    super.key,
    required this.name,
    required this.category,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final emoji = getItemEmoji(name, category);
    return Center(
      child: Text(
        emoji,
        style: TextStyle(fontSize: size * 0.55),
      ),
    );
  }
}
