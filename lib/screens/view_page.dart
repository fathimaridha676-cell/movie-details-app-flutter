import 'package:flutter/material.dart';
import 'package:noname/providers/provider.dart';
import 'package:provider/provider.dart';

class ViewPage extends StatefulWidget {
  Movie movie;

  ViewPage({super.key, required this.movie});

  @override
  State<ViewPage> createState() => _ViewPageState();
}

class _ViewPageState extends State<ViewPage> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    context.read<MovieProvider>().fetchMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: CustomScrollView(
        slivers: [
          /// 🎬 APP BAR WITH BACKDROP
          SliverAppBar(
            backgroundColor: Colors.black,
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  /// Backdrop Image
                  widget.movie.backdrop != null
                      ? Image.network(
                          "https://image.tmdb.org/t/p/original/${widget.movie.backdrop!}",
                          fit: BoxFit.cover,
                        )
                      : Container(color: Colors.grey),

                  /// Gradient Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black, Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// 🎥 MOVIE DETAILS
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Title
                  Text(
                    widget.movie.title,
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// Description
                  Text(
                    widget.movie.description,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// Cast Section
                  const Text(
                    "Cast",
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  FutureProvider<List<Cast>>(
                    create: (context) async {
                      return await context
                          .read<MovieProvider>()
                          .getCastsForAMovie(widget.movie);
                    },
                    initialData: [],
                    child: Consumer<List<Cast>>(
                      builder: (context, casts, _) {
                        return SizedBox(
                          height: 140,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: casts.length,
                            itemBuilder: (context, index) {
                              return Container(
                                width: 100,
                                margin: const EdgeInsets.only(right: 12),
                                child: Column(
                                  children: [
                                    /// Cast Image
                                    CircleAvatar(
                                      radius: 40,
                                      backgroundImage:
                                          casts[index].image != null
                                          ? NetworkImage(
                                              "https://image.tmdb.org/t/p/original/${casts[index].image!}",
                                            )
                                          : null,
                                      backgroundColor: Colors.grey,
                                    ),

                                    const SizedBox(height: 8),

                                    /// Cast Name
                                    Text(
                                      casts[index].name,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// 🎬 Add / Remove Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      icon: Icon(
                        widget.movie.isOnMyList ? Icons.remove : Icons.add,
                      ),
                      label: Text(
                        widget.movie.isOnMyList
                            ? "Remove from My List"
                            : "Add to My List",
                        style: const TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 8,
                      ),
                      onPressed: () async {
                        if (widget.movie.isOnMyList) {
                          await context.read<MovieProvider>().removeFromList(
                            widget.movie.id,
                          );
                        } else {
                          await context.read<MovieProvider>().addToList(
                            widget.movie,
                          );
                        }

                        setState(() {});
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
