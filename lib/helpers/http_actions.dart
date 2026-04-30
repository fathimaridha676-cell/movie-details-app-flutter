import 'package:dio/dio.dart';

Dio dio = Dio();

Future<List> fakeApi() async {
  final response = await dio.get(
    'https://api.themoviedb.org/3/movie/popular',
    queryParameters: {'api_key': "121310dc95670906b7feaad3bfa5a510"},
  );
  return response.data['results'];
}

Future<List<Map>> getCasts(String movieId) async {
  final response = await dio.get(
    'https://api.themoviedb.org/3/movie/$movieId/credits',
    queryParameters: {'api_key': "121310dc95670906b7feaad3bfa5a510"},
  );
  return response.data['cast'].cast<Map>();
}

Future<Map> getMovie(String movieId) async {
  final response = await dio.get(
    'https://api.themoviedb.org/3/movie/$movieId',
    queryParameters: {'api_key': "121310dc95670906b7feaad3bfa5a510"},
  );
  return response.data;
}

Future<List<Map>> searchMovieFromApi(String query) async {
  final response = await dio.get(
    'https://api.themoviedb.org/3/search/movie',
    queryParameters: {
      'api_key': "121310dc95670906b7feaad3bfa5a510",
      'query': query,
    },
  );
  return response.data['results'].cast<Map>();
}
