import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tfd_option_model.dart';
import '../models/tfd_menu_item_model.dart';
import '../models/tfd_fila_item_model.dart';


/*
  Service do TFD no Flutter.

  Ele centraliza as chamadas da API do módulo.
*/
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
        if (localTrabalhoId != null)
          'localTrabalhoId': localTrabalhoId,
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

    /*
      Além de salvar no backend, vamos salvar localmente no app.
      Isso ajuda o Flutter a lembrar o contexto atual.
    */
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

    final response = await dio.get(
      'http://192.168.0.12:3000/modules/tfd/menu',
    );

    final items = response.data['data']['items'] as List;

    return items
        .map((item) => TfdMenuItemModel.fromJson(item))
        .toList();
  }
    Future<List<TfdFilaItemModel>> getFila() async {
    await _setAuthHeader();

    final response = await dio.get(
      'http://192.168.0.12:3000/modules/tfd/fila',
    );

    final List<dynamic> lista = response.data['data'] ?? [];

    return lista
        .map((item) => TfdFilaItemModel.fromJson(item))
        .toList();
  }
}