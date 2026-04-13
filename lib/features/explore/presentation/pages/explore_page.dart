import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/mock_data.dart';
import '../bloc/explore_bloc.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ExploreBloc>()..add(LoadExploreEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Explore',
              style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            BlocBuilder<ExploreBloc, ExploreState>(
              builder: (context, state) {
                if (state is! ExploreLoaded) return const SizedBox.shrink();
                return IconButton(
                  icon: Icon(
                      state.isGridView ? Icons.view_list : Icons.grid_view),
                  onPressed: () =>
                      context.read<ExploreBloc>().add(ToggleViewModeEvent()),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<ExploreBloc, ExploreState>(
          builder: (context, state) {
            return Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by username or caption…',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                context
                                    .read<ExploreBloc>()
                                    .add(const SearchChangedEvent(''));
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                    ),
                    onChanged: (q) =>
                        context.read<ExploreBloc>().add(SearchChangedEvent(q)),
                  ),
                ),

                // Category chips
                if (state is ExploreLoaded) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: MockData.categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final tag = MockData.categories[i];
                        final isActive = tag == state.activeTag;
                        return FilterChip(
                          label: Text(tag),
                          selected: isActive,
                          onSelected: (_) => context
                              .read<ExploreBloc>()
                              .add(FilterByTagEvent(tag)),
                          selectedColor:
                              const Color(0xFFFF2D55).withOpacity(0.2),
                          checkmarkColor: const Color(0xFFFF2D55),
                        );
                      },
                    ),
                  ),
                ],

                const SizedBox(height: 8),

                // Body content
                Expanded(
                  child: _buildBody(context, state),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ExploreState state) {
    if (state is ExploreLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is ExploreError) {
      return Center(child: Text(state.message));
    }
    if (state is ExploreLoaded) {
      final items = [
        ...state.videos.map((v) => _ExploreItem(
              id: v.id,
              imageUrl: v.thumbnail,
              label: v.username,
              isVideo: true,
            )),
        ...state.images.map((i) => _ExploreItem(
              id: i.id,
              imageUrl: i.url,
              label: i.username,
              isVideo: false,
            )),
      ];

      if (items.isEmpty) {
        return const Center(child: Text('No results found'));
      }

      if (state.isGridView) {
        return CustomScrollView(
          slivers: [
            // Trending section
            if (state.query.isEmpty) ...[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text('🔥 Trending',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: MockData.trending.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final t = MockData.trending[i];
                      return Chip(
                        label: Text('${t['tag']}  ${t['count']}',
                            style: const TextStyle(fontSize: 12)),
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
            ],
            SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (_, index) => _GridTile(item: items[index]),
                childCount: items.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
              ),
            ),
          ],
        );
      } else {
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, index) => _ListTile(item: items[index]),
        );
      }
    }
    return const SizedBox.shrink();
  }
}

class _ExploreItem {
  final String id;
  final String imageUrl;
  final String label;
  final bool isVideo;
  const _ExploreItem({
    required this.id,
    required this.imageUrl,
    required this.label,
    required this.isVideo,
  });
}

class _GridTile extends StatelessWidget {
  final _ExploreItem item;
  const _GridTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(imageUrl: item.imageUrl, fit: BoxFit.cover),
        if (item.isVideo)
          const Positioned(
            top: 4,
            right: 4,
            child: Icon(Icons.play_circle_fill, color: Colors.white, size: 18),
          ),
      ],
    );
  }
}

class _ListTile extends StatelessWidget {
  final _ExploreItem item;
  const _ListTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: item.imageUrl,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
        ),
      ),
      title: Text(item.label),
      subtitle: Text(item.isVideo ? 'Video' : 'Photo'),
      trailing: item.isVideo
          ? const Icon(Icons.play_arrow)
          : const Icon(Icons.image_outlined),
    );
  }
}
