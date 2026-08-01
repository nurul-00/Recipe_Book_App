import 'package:flutter/material.dart';
import '../models/recipe.dart';

/// Vertical card style used in the "Popular Recipes" grid on Home.
class RecipeGridCard extends StatelessWidget {
  final Recipe recipe;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;

  const RecipeGridCard({
    super.key,
    required this.recipe,
    required this.isBookmarked,
    required this.onTap,
    required this.onBookmarkTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 160,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: recipe.image.isNotEmpty
                        ? Image.network(recipe.image, fit: BoxFit.cover)
                        : Container(color: Colors.grey[300]),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: _RatingPill(rating: recipe.rating),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: _BookmarkButton(
                    filled: isBookmarked,
                    onTap: onBookmarkTap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              recipe.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              'By: ${recipe.author}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal list-row card used in "Recipes of the Week" and Saved list.
class RecipeListTile extends StatelessWidget {
  final Recipe recipe;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmarkTap;

  const RecipeListTile({
    super.key,
    required this.recipe,
    required this.isBookmarked,
    required this.onTap,
    required this.onBookmarkTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 64,
                height: 64,
                child: recipe.image.isNotEmpty
                    ? Image.network(recipe.image, fit: BoxFit.cover)
                    : Container(color: Colors.grey[300]),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 2),
                      Text('${recipe.rating}',
                          style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                  Text('By: ${recipe.author}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                ],
              ),
            ),
            _BookmarkButton(filled: isBookmarked, onTap: onBookmarkTap),
          ],
        ),
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  final double rating;
  const _RatingPill({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, color: Colors.amber, size: 12),
          const SizedBox(width: 2),
          Text('$rating', style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  final bool filled;
  final VoidCallback onTap;
  const _BookmarkButton({required this.filled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(
          filled ? Icons.bookmark : Icons.bookmark_border,
          color: filled ? Colors.deepOrange : Colors.grey[500],
          size: 18,
        ),
      ),
    );
  }
}
