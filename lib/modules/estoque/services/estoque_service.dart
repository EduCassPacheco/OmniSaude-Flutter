import '../../../shared/services/api_service.dart';
import '../models/estoque_option_model.dart';
import 'package:flutter/foundation.dart';

class EstoqueService {
  final dio = ApiService.instance.client;

  Future<Map<String, dynamic>> getContext() async {
  final response = await dio.get('/modules/estoque/context');

  

  final data = Map<String, dynamic>.from(response.data);
  debugPrint('STATUS ESTOQUE CONTEXT: ${response.statusCode}');
  debugPrint('DATA ESTOQUE CONTEXT: ${response.data}');

  return {
    'estabelecimentos': (data['estabelecimentos'] as List? ?? [])
        .map((e) => EstoqueOptionModel.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    'locais': (data['locais'] as List? ?? [])
        .map((e) => EstoqueOptionModel.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    'setores': (data['setores'] as List? ?? [])
        .map((e) => EstoqueOptionModel.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  };
}

  Future<List<EstoqueOptionModel>> getLocais(String estabelecimentoCnes) async {
    final response = await dio.get(
      '/modules/estoque/locais/$estabelecimentoCnes',
    );

    return (response.data as List)
        .map((e) => EstoqueOptionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<EstoqueOptionModel>> getSetores(String localId) async {
    final response = await dio.get('/modules/estoque/setores/$localId');

    return (response.data as List)
        .map((e) => EstoqueOptionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveContext({
    required String estabelecimentoCnes,
    required String localTrabalhoId,
    required String setorTrabalhoId,
  }) async {
    await dio.post(
      '/modules/estoque/context',
      data: {
        'estabelecimentoCnes': estabelecimentoCnes,
        'localTrabalhoId': localTrabalhoId,
        'setorTrabalhoId': setorTrabalhoId,
      },
    );
  }
}