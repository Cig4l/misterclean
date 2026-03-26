import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_constants.dart';
import '../models/cat_model.dart';

final httpClientProvider = Provider<http.Client>((ref) => http.Client());

final catRemoteDataSourceProvider = Provider<CatRemoteDataSourceImpl>((ref) {
  return CatRemoteDataSourceImpl(httpClient: ref.watch(httpClientProvider));
});

abstract class CatRemoteDataSource {
  Future<List<CatModel>> getCats(int page, int limit);
}

class CatRemoteDataSourceImpl implements CatRemoteDataSource {
  final http.Client httpClient;

  String apiVersion = 'v1';

  CatRemoteDataSourceImpl({required this.httpClient});

  @override
  // ! 1.1.1 S — Single Responsibility Principle (SRP) / Curly's Law
  Future<List<CatModel>> getCats(int page, int limit) async {
    String path;
    // ! 3.1.2. Enum switch case
    // ? Remplacer par switch case + enum apiVersions
    if (apiVersion == 'v1') {
      // ! 1.1.2 O — Open/Closed Principle (OCP)
      // ! 3.1.1. Évitez les données "hard-codées"
      // ? Les mettre dans une enum de path ou dans un fichier avec les constantes globales ?
      path = '/v1/breeds';
    } else if (apiVersion == 'v2') {
      path = '/v2/breeds';
    } else {
      path = '/v1/breeds';
    }

    final queryParameters = {
      'limit': '$limit',
      'page': '$page',
    };
    final uri = Uri.https(
      ApiConstants.catApiBaseUrl,
      path,
      queryParameters,
    );

    final response = await httpClient.get(uri);

    if (response.statusCode != 200) {
      throw ServerFailure('Cat API returned status ${response.statusCode}');
    }

    final List<dynamic> jsonList = jsonDecode(response.body);
    return jsonList
        .map((json) => CatModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
