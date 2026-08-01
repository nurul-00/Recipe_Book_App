import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/saved_recipes_service.dart';
import '../widgets/recipe_card.dart';
import 'details_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  String _tab = 'untried'; // 'untried' or 'made_it'
  List<Recipe> _recipes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await SavedRecipesService.getByStatus(_tab);
    setState(() {
      _recipes = data.map((e) => Recipe.fromLocalJson(e)).toList();
      _loading = false;
    });
  }

  Future<void> _remove(int id) async {
    await SavedRecipesService.removeRecipe(id);
    _load();
  }

  void _switchTab(String tab) {
    setState(() => _tab = tab);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {},
                ),
                const Expanded(
                  child: Text(
                    'Saved Recipes',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
                IconButton(icon: const Icon(Icons.search), onPressed: () {}),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _TabPill(
                  label: 'Untried',
                  selected: _tab == 'untried',
                  onTap: () => _switchTab('untried'),
                ),
                const SizedBox(width: 10),
                _TabPill(
                  label: 'Made it',
                  selected: _tab == 'made_it',
                  onTap: () => _switchTab('made_it'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _recipes.isEmpty
                    ? Center(
                        child: Text(
                          _tab == 'untried'
                              ? 'No untried recipes saved yet.'
                              : 'No recipes marked as made yet.',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _recipes.length,
                        itemBuilder: (context, i) {
                          final r = _recipes[i];
                          return Dismissible(
                            key: ValueKey(r.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => _remove(r.id),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              child: const Icon(Icons.delete,
                                  color: Colors.redAccent),
                            ),
                            child: RecipeListTile(
                              recipe: r,
                              isBookmarked: true,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DetailsScreen(recipeId: r.id),
                                  ),
                                ).then((_) => _load());
                              },
                              onBookmarkTap: () => _remove(r.id),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabPill(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFF6A3D) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
