// import 'dart:nativewrappers/_internal/vm/lib/ffi_native_type_patch.dart';

import 'package:flutter/material.dart';
import 'package:noname/database/database.dart';
import 'package:noname/helpers/http_actions.dart';
import 'package:noname/screens/my_list.dart';

class Cast {
  String name;
  String? image;
  Cast({required this.name, required this.image});
}

class Movie {
  String id;
  String title;
  String description;
  String? image;
  String? backdrop;

  bool isOnMyList = false;
  Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.backdrop,

    this.isOnMyList = false,
  });
}

class MovieProvider extends ChangeNotifier {
  List<Movie> movies = [];
  List<Movie> listItems = [];
  Future fetchMovies() async {
    List data = await fakeApi();
    String? user = await secureStore.read(key: 'id');
    if (user == null) {
      return;
    }

    int userId = int.parse(user);

    // List<int> myListIds = listItems.map((e) => int.parse(e.id)).toList();

    movies = data
        .map(
          (e) => Movie(
            id: e['id'].toString(),
            title: e['original_title'],
            description: e['overview'],
            image: e['poster_path'],
            backdrop: e['backdrop_path'],
          ),
        )
        .toList();

    List<Map> myListFromDb = await database.getMoviesFromList(userId);
    for (var element in myListFromDb) {
      if (movies.any((e) => e.id == element['id'])) {
        movies.firstWhere((e) => e.id == element['id']).isOnMyList = true;
      }
    }
    // listItems = (await database.getMoviesFromList(userId)).map((x) {
    //   Movie mv = movies.firstWhere((element) => element.id == x['id']);
    //   mv.isOnMyList = true;

    //   return mv;
    // }).toList();
    // List<Map> itemFromList = await database.getMoviesFromList(userId);

    // listItems = itemFromList.map((x) {
    //   Movie mv = movies.firstWhere(
    //     (element) => element.id == x['id'],
    //     orElse: () => movies.first,
    //   );

    //   mv.isOnMyList = true;
    //   return mv;
    // }).toList();

    notifyListeners();
  }

  Future addToList(Movie movie) async {
    int userId = int.parse((await secureStore.read(key: 'id'))!);
    await database.insertMovie(movie.id, userId);
    movie.isOnMyList = true;
    notifyListeners();
  }

  Future removeFromList(String id) async {
    await database.deleteMovie(id);
    for (var element in movies) {
      if (element.id == id) {
        element.isOnMyList = false;
      }
    }
    notifyListeners();
  }

  Future<List<Cast>> getCastsForAMovie(Movie m) async {
    List<Map> casts = await getCasts(m.id);
    return casts
        .map((e) => Cast(name: e['name'], image: e['profile_path']))
        .toList();
  }

  Future<List<Movie>> getMyList() async {
    int userId = int.parse((await secureStore.read(key: 'id'))!);
    List<Map> mvFromDb = await database.getMoviesFromList(userId);
    List<Movie> movieList = [];
    for (var element in mvFromDb) {
      Movie mv;

      if (movies.any((e) => e.id == element['id'])) {
        mv = movies.firstWhere((e) => e.id == element['id']);
        mv.isOnMyList = true;
      } else {
        Map mvData = await getMovie(element['id']);
        mv = Movie(
          id: element['id'],
          title: mvData['title'],
          description: mvData['overview'],
          image: mvData['poster_path'],
          backdrop: mvData['backdrop_path'],
          isOnMyList: true,
        );
      }

      movieList.add(mv);
    }
    return movieList;
  }

  Future<List<Movie>> searchMovies(String query) async {
    List data = await searchMovieFromApi(query);
    List<Movie> movies = data
        .map(
          (e) => Movie(
            id: e['id'].toString(),
            title: e['original_title'],
            description: e['overview'],
            image: e['poster_path'],
            backdrop: e['backdrop_path'],
          ),
        )
        .toList();

    return movies;
  }
}
