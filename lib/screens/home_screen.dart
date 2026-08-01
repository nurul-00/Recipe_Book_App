import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';
import '../services/saved_recipes_service.dart';
import '../widgets/recipe_card.dart';
import '../widgets/category_chip.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _categories = ['All', 'Breakfast', 'Lunch', 'Dinner'];
  String _selectedCategory = 'All';

  List<Recipe> _popularRecipes = [];
  List<Recipe> _weeklyRecipes = [];
  Set<int> _savedIds = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final type = _selectedCategory == 'All'
          ? ''
          : _selectedCategory == 'Breakfast'
              ? 'breakfast'
              : _selectedCategory == 'Lunch'
                  ? 'lunch'
                  : 'main course';

      final results = await Future.wait([
        ApiService.searchRecipes(type: type, number: 10),
        ApiService.getRandomRecipes(number: 6),
      ]);

      final saved = await SavedRecipesService.getByStatus('untried') +
          await SavedRecipesService.getByStatus('made_it');

      setState(() {
        _popularRecipes = results[0];
        _weeklyRecipes = results[1];
        _savedIds = saved.map((e) => e['id'] as int).toSet();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _toggleBookmark(Recipe recipe) async {
    await SavedRecipesService.toggleSaved(recipe);
    final saved = await SavedRecipesService.getByStatus('untried') +
        await SavedRecipesService.getByStatus('made_it');
    setState(() {
      _savedIds = saved.map((e) => e['id'] as int).toSet();
    });
  }

  void _openDetails(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailsScreen(recipeId: recipe.id)),
    ).then((_) => _loadData());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Color(0xFFE0E0E0),
                  child: Icon(Icons.person, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome Back!',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text('Recipe Explorer',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_none),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Categories',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _categories
                    .map((c) => CategoryChip(
                          label: c,
                          selected: c == _selectedCategory,
                          onTap: () {
                            setState(() => _selectedCategory = c);
                            _loadData();
                          },
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Popular Recipes',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _ErrorBox(message: _error!, onRetry: _loadData)
            else
              SizedBox(
                height: 220,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _popularRecipes.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) {
                    final r = _popularRecipes[i];
                    return RecipeGridCard(
                      recipe: r,
                      isBookmarked: _savedIds.contains(r.id),
                      onTap: () => _openDetails(r),
                      onBookmarkTap: () => _toggleBookmark(r),
                    );
                  },
                ),
              ),
            const SizedBox(height: 24),
            const Text('Recipes of The Week',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            if (!_loading && _error == null)
              ..._weeklyRecipes.map((r) => RecipeListTile(
                    recipe: r,
                    isBookmarked: _savedIds.contains(r.id),
                    onTap: () => _openDetails(r),
                    onBookmarkTap: () => _toggleBookmark(r),
                  )),
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorBox({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 32),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.redAccent, fontSize: 12),
          ),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
