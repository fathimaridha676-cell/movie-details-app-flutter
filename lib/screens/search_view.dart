import 'package:flutter/material.dart';
import 'package:noname/providers/provider.dart';
import 'package:noname/screens/home_page.dart';
import 'package:noname/screens/my_list.dart';
import 'package:noname/screens/profile_page.dart';
import 'package:noname/screens/search_page.dart';
import 'package:noname/screens/view_all.dart';
import 'package:noname/screens/view_page.dart';
import 'package:provider/provider.dart';

class SearchView extends StatelessWidget {
  String query;
  SearchView({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      /// 🔥 Modern AppBar
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          "Results for \"$query\"",
          style: const TextStyle(
            color: Colors.amber,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.amber),
      ),

      body: FutureProvider<List<Movie>?>(
        create: (ctx) async {
          return await context.read<MovieProvider>().searchMovies(query);
        },
        initialData: null,
        child: Consumer<List<Movie>?>(
          builder: (context, movies, _) {
            /// ⏳ Loading
            if (movies == null) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.amber),
              );
            }

            /// ❌ No Results
            if (movies.isEmpty) {
              return const Center(
                child: Text(
                  "No movies found 😔",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              );
            }

            /// 🎬 Grid View
            return Padding(
              padding: const EdgeInsets.all(12),
              child: GridView.builder(
                itemCount: movies.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.65,
                ),
                itemBuilder: (context, index) {
                  final movie = movies[index];

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ViewPage(movie: movie),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.6),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// 🎥 Movie Image
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: movie.image != null
                                  ? Image.network(
                                      "https://image.tmdb.org/t/p/original/${movie.image!}",
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                    )
                                  : Container(color: Colors.grey),
                            ),
                          ),

                          const SizedBox(height: 8),

                          /// 🎬 Movie Title
                          Text(
                            movie.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
