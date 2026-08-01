import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';
import '../services/saved_recipes_service.dart';

class DetailsScreen extends StatefulWidget {
  final int recipeId;
  const DetailsScreen({super.key, required this.recipeId});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  Recipe? _recipe;
  bool _loading = true;
  bool _saved = false;
  bool _expanded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final recipe = await ApiService.getRecipeDetail(widget.recipeId);
      final saved = await SavedRecipesService.isSaved(recipe.id);
      setState(() {
        _recipe = recipe;
        _saved = saved;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _toggleBookmark() async {
    if (_recipe == null) return;
    await SavedRecipesService.toggleSaved(_recipe!);
    setState(() => _saved = !_saved);
  }

  Future<void> _watchVideo() async {
    if (_recipe == null || _recipe!.sourceUrl.isEmpty) return;
    final uri = Uri.parse(_recipe!.sourceUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error ?? 'Could not load recipe')),
      );
    }

    final r = _recipe!;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            leading: _CircleIconButton(
              icon: Icons.arrow_back,
              onTap: () => Navigator.pop(context),
            ),
            actions: [
              _CircleIconButton(
                icon: _saved ? Icons.bookmark : Icons.bookmark_border,
                onTap: _toggleBookmark,
                color: _saved ? Colors.deepOrange : null,
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: r.image.isNotEmpty
                  ? Image.network(r.image, fit: BoxFit.cover)
                  : Container(color: Colors.grey[300]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(r.title,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star,
                              color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Text('${r.rating}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _InfoPill(icon: Icons.access_time, text: '${r.readyInMinutes} mins'),
                      const SizedBox(width: 10),
                      _InfoPill(icon: Icons.bar_chart, text: r.difficulty),
                      const SizedBox(width: 10),
                      _InfoPill(icon: Icons.local_fire_department, text: '${r.calories} Cal'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('By: ${r.author}',
                      style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 24),
                  const Text('Ingredients',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  if (r.ingredients.isEmpty)
                    Text('No ingredient data available.',
                        style: TextStyle(color: Colors.grey[500]))
                  else
                    SizedBox(
                      height: 90,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: r.ingredients.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 16),
                        itemBuilder: (context, i) {
                          final ing = r.ingredients[i];
                          return SizedBox(
                            width: 68,
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: Colors.orange.shade50,
                                  backgroundImage: ing.image.isNotEmpty
                                      ? NetworkImage(ing.image)
                                      : null,
                                  child: ing.image.isEmpty
                                      ? const Icon(Icons.restaurant, size: 20)
                                      : null,
                                ),
                                const SizedBox(height: 6),
                                Text(ing.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 11)),
                                Text(ing.amountText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 10, color: Colors.grey[500])),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 24),
                  const Text('Description',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    r.plainSummary,
                    maxLines: _expanded ? null : 3,
                    overflow:
                        _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey[700], height: 1.4),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: Text(
                      _expanded ? 'Show Less' : 'Read More',
                      style: const TextStyle(
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ElevatedButton.icon(
            onPressed: _watchVideo,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6A3D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
            icon: const Icon(Icons.play_circle_fill),
            label: const Text('Watch Videos'),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  const _CircleIconButton({required this.icon, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CircleAvatar(
        backgroundColor: Colors.white,
        child: IconButton(
          icon: Icon(icon, color: color ?? Colors.black87),
          onPressed: onTap,
        ),
      ),
    );
  }
}
