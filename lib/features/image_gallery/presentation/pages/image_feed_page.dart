import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../bloc/image_gallery_bloc.dart';

class ImageFeedPage extends StatelessWidget {
  const ImageFeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ImageGalleryBloc>()..add(const LoadImagesEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gallery',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        body: BlocBuilder<ImageGalleryBloc, ImageGalleryState>(
          builder: (context, state) {
            if (state is ImageGalleryLoading) {
              return _buildShimmerGrid();
            }
            if (state is ImageGalleryError) {
              return Center(child: Text(state.message));
            }
            if (state is ImageGalleryLoaded) {
              return MasonryGridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                padding: const EdgeInsets.all(8),
                itemCount: state.images.length,
                itemBuilder: (context, index) {
                  final image = state.images[index];
                  return GestureDetector(
                    onTap: () => context.go(
                      '/gallery/viewer',
                      extra: {
                        'images': state.images.map((i) => i.url).toList(),
                        'index': index,
                      },
                    ),
                    child: Hero(
                      tag: 'image_${image.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: image.url,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              height: 150 + (index % 3) * 50.0,
                              color: Colors.white,
                            ),
                          ),
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.broken_image),
                        ),
                      ),
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return MasonryGridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      padding: const EdgeInsets.all(8),
      itemCount: 10,
      itemBuilder: (_, index) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 150 + (index % 3) * 50.0,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
