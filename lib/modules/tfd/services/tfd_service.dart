import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/tfd_option_model.dart';
import '../models/tfd_menu_item_model.dart';
import '../models/tfd_fila_item_model.dart';
import '../models/tfd_simple_option_model.dart';

class TfdService {
  final Dio dio;

  TfdService(this.dio);

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _setAuthHeader() async {
    final token = await _getToken();

    if (token != null && token.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      dio.options.headers.remove('Authorization');
    }
  }

  Future<Map<String, List<TfdOptionModel>>> getContext({
    String? estabelecimentoCnes,
    String? localTrabalhoId,
  }) async {
    await _setAuthHeader();

    final response = await dio.get(
      'http://192.168.0.12:3000/modules/tfd/context',
      queryParameters: {
        if (estabelecimentoCnes != null)
          'estabelecimentoCnes': estabelecimentoCnes,
        if (localTrabalhoId != null) 'localTrabalhoId': localTrabalhoId,
      },
    );

    final data = response.data['data'];

    final estabelecimentos = (data['estabelecimentos'] as List)
        .map((item) => TfdOptionModel.fromJson(item))
        .toList();

    final locais = (data['locais'] as List)
        .map((item) => TfdOptionModel.fromJson(item))
        .toList();

    final setores = (data['setores'] as List)
        .map((item) => TfdOptionModel.fromJson(item))
        .toList();

    return {
      'estabelecimentos': estabelecimentos,
      'locais': locais,
      'setores': setores,
    };
  }

  Future<List<TfdOptionModel>> getLocais(String estabelecimentoCnes) async {
    await _setAuthHeader();

    final response = await dio.get(
      'http://192.168.0.12:3000/modules/tfd/locais/$estabelecimentoCnes',
    );

    return (response.data['data'] as List)
        .map((item) => TfdOptionModel.fromJson(item))
        .toList();
  }

  Future<List<TfdOptionModel>> getSetores(String localTrabalhoId) async {
    await _setAuthHeader();

    final response = await dio.get(
      'http://192.168.0.12:3000/modules/tfd/setores/$localTrabalhoId',
    );

    return (response.data['data'] as List)
        .map((item) => TfdOptionModel.fromJson(item))
        .toList();
  }

  Future<void> saveContext({
    required String estabelecimentoCnes,
    required String localTrabalhoId,
    required String setorTrabalhoId,
  }) async {
    await _setAuthHeader();

    final response = await dio.post(
      'http://192.168.0.12:3000/modules/tfd/context',
      data: {
        'estabelecimentoCnes': estabelecimentoCnes,
        'localTrabalhoId': localTrabalhoId,
        'setorTrabalhoId': setorTrabalhoId,
      },
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tfd_estabelecimento_cnes', estabelecimentoCnes);
    await prefs.setString('tfd_local_trabalho_id', localTrabalhoId);
    await prefs.setString('tfd_setor_trabalho_id', setorTrabalhoId);

    if (response.data['success'] != true) {
      throw Exception(response.data['message'] ?? 'Erro ao salvar contexto');
    }
  }

  Future<List<TfdMenuItemModel>> getMenu() async {
    await _setAuthHeader();

    final response = await dio.get('http://192.168.0.12:3000/modules/tfd/menu');

    final items = response.data['data']['items'] as List;

    return items.map((item) => TfdMenuItemModel.fromJson(item)).toList();
  }

  Future<List<TfdFilaItemModel>> getFila({String busca = ''}) async {
    await _setAuthHeader();

    final prefs = await SharedPreferences.getInstance();
    final estabelecimentoCnes = prefs.getString('tfd_estabelecimento_cnes');

    if (estabelecimentoCnes == null || estabelecimentoCnes.isEmpty) {
      throw Exception('Estabelecimento do TFD não encontrado');
    }

    final response = await dio.get(
      'http://192.168.0.12:3000/modules/tfd/fila',
      queryParameters: {
        'estabelecimentoCnes': estabelecimentoCnes,
        'busca': busca,
      },
    );

    final List<dynamic> lista = response.data['data'] ?? [];

    return lista.map((item) => TfdFilaItemModel.fromJson(item)).toList();
  }

  Future<Map<String, dynamic>> getFilaDetalhe(int id) async {
    await _setAuthHeader();

    final response = await dio.get(
      'http://192.168.0.12:3000/modules/tfd/fila/$id',
    );

    return Map<String, dynamic>.from(response.data['data']);
  }

  Future<Map<String, dynamic>> getCidadaoByDoc(String doc) async {
    await _setAuthHeader();

    final response = await dio.get(
      'http://192.168.0.12:3000/modules/tfd/fila/by-doc/$doc',
    );

    return Map<String, dynamic>.from(response.data['data'] ?? {});
  }

  TfdSimpleOptionModel _parseSimpleOption(dynamic item) {
    final map = Map<String, dynamic>.from(item as Map);

    final dynamic value = map['value'] ?? map['id'];
    final String label =
        (map['label'] ?? map['descricao'] ?? map['nome'] ?? map['text'] ?? '')
            .toString();

    return TfdSimpleOptionModel(value: value?.toString() ?? '', label: label);
  }

  Future<Map<String, List<TfdSimpleOptionModel>>> getFilaFormData() async {
    await _setAuthHeader();

    final response = await dio.get(
      'http://192.168.0.12:3000/modules/tfd/fila/form-data',
    );

    final data = Map<String, dynamic>.from(response.data['data'] ?? {});

    return {
      'especialidades': (data['especialidades'] as List? ?? [])
          .map(_parseSimpleOption)
          .toList(),
      'cidades': (data['cidades'] as List? ?? [])
          .map(_parseSimpleOption)
          .toList(),
      'prioridadesLegais': (data['prioridadesLegais'] as List? ?? [])
          .map(_parseSimpleOption)
          .toList(),
      'tiposSaida': (data['tiposSaida'] as List? ?? [])
          .map(_parseSimpleOption)
          .toList(),
    };
  }

  Future<void> createFilaComCidadao({
    required Map<String, dynamic> cidadao,
    required Map<String, dynamic> fila,
  }) async {
    await _setAuthHeader();

    final prefs = await SharedPreferences.getInstance();
    final estabelecimentoCnes = prefs.getString('tfd_estabelecimento_cnes');

    if (estabelecimentoCnes == null || estabelecimentoCnes.isEmpty) {
      throw Exception('Estabelecimento do TFD não encontrado');
    }

    final response = await dio.post(
      'http://192.168.0.12:3000/modules/tfd/fila',
      data: {
        'estabelecimentoCnes': estabelecimentoCnes,
        'cidadao': cidadao,
        'fila': fila,
      },
    );

    final data = response.data;

    if (data is Map<String, dynamic>) {
      if (data['success'] != true) {
        throw Exception(data['message']?.toString() ?? 'Erro ao salvar');
      }
      return;
    }

    if (data is String) {
      throw Exception(data);
    }

    throw Exception('Resposta inválida do servidor');
  }

  Future<void> updateFilaComCidadao({
    required int idFila,
    required Map<String, dynamic> cidadao,
    required Map<String, dynamic> fila,
  }) async {
    await _setAuthHeader();

    final prefs = await SharedPreferences.getInstance();
    final estabelecimentoCnes = prefs.getString('tfd_estabelecimento_cnes');

    if (estabelecimentoCnes == null || estabelecimentoCnes.isEmpty) {
      throw Exception('Estabelecimento do TFD não encontrado');
    }

    final response = await dio.put(
      'http://192.168.0.12:3000/modules/tfd/fila/$idFila',
      data: {
        'estabelecimentoCnes': estabelecimentoCnes,
        'cidadao': cidadao,
        'fila': fila,
      },
    );

    final data = response.data;

    if (data is Map<String, dynamic>) {
      if (data['success'] != true) {
        throw Exception(data['message']?.toString() ?? 'Erro ao atualizar');
      }
      return;
    }

    if (data is String) {
      throw Exception(data);
    }

    throw Exception('Resposta inválida do servidor');
  }
}
