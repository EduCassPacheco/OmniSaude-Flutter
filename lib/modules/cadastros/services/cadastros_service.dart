import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/destino_model.dart';
import '../models/veiculo_model.dart';
import '../models/motorista_model.dart';

class CadastrosService {
  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<String> _baseUrl() async {
    final prefs = await SharedPreferences.getInstance();

    final apiUrl = prefs.getString('api_url') ?? 'http://localhost:3000';

    return '$apiUrl/modules/cadastros';
  }

  Future<List<DestinoModel>> getDestinos() async {
    final url = Uri.parse('${await _baseUrl()}/destinos');
    final response = await http.get(url, headers: await _headers());

    print('URL DESTINOS: $url');
    print('STATUS DESTINOS: ${response.statusCode}');
    print('BODY DESTINOS: ${response.body}');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body['data'] as List)
          .map((e) => DestinoModel.fromJson(e))
          .toList();
    }

    throw Exception('Erro ${response.statusCode} ao buscar destinos');
  }

  Future<List<VeiculoModel>> getVeiculos() async {
    final url = Uri.parse('${await _baseUrl()}/veiculos');
    final response = await http.get(url, headers: await _headers());

    print('URL VEICULOS: $url');
    print('STATUS VEICULOS: ${response.statusCode}');
    print('BODY VEICULOS: ${response.body}');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body['data'] as List)
          .map((e) => VeiculoModel.fromJson(e))
          .toList();
    }

    throw Exception('Erro ${response.statusCode} ao buscar veículos');
  }

  Future<List<MotoristaModel>> getMotoristas() async {
    final url = Uri.parse('${await _baseUrl()}/motoristas');
    final response = await http.get(url, headers: await _headers());

    print('URL MOTORISTAS: $url');
    print('STATUS MOTORISTAS: ${response.statusCode}');
    print('BODY MOTORISTAS: ${response.body}');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body['data'] as List)
          .map((e) => MotoristaModel.fromJson(e))
          .toList();
    }

    throw Exception('Erro ${response.statusCode} ao buscar motoristas');
  }

  Future<void> createDestino(DestinoModel model) async {
    final url = Uri.parse('${await _baseUrl()}/destinos');

    final response = await http.post(
      url,
      headers: await _headers(),
      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Erro ${response.statusCode} ao cadastrar destino');
    }
  }

  Future<void> updateDestino(int id, DestinoModel model) async {
    final url = Uri.parse('${await _baseUrl()}/destinos/$id');

    final response = await http.put(
      url,
      headers: await _headers(),
      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Erro ${response.statusCode} ao atualizar destino');
    }
  }

  Future<void> createVeiculo(VeiculoModel model) async {
    final url = Uri.parse('${await _baseUrl()}/veiculos');

    final response = await http.post(
      url,
      headers: await _headers(),
      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Erro ${response.statusCode} ao cadastrar veículo');
    }
  }

  Future<void> updateVeiculo(int id, VeiculoModel model) async {
    final url = Uri.parse('${await _baseUrl()}/veiculos/$id');

    final response = await http.put(
      url,
      headers: await _headers(),
      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Erro ${response.statusCode} ao atualizar veículo');
    }
  }

  Future<void> createMotorista(MotoristaModel model) async {
    final url = Uri.parse('${await _baseUrl()}/motoristas');

    final response = await http.post(
      url,
      headers: await _headers(),
      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Erro ${response.statusCode} ao cadastrar motorista');
    }
  }

  Future<void> updateMotorista(int id, MotoristaModel model) async {
    final url = Uri.parse('${await _baseUrl()}/motoristas/$id');

    final response = await http.put(
      url,
      headers: await _headers(),
      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Erro ${response.statusCode} ao atualizar motorista');
    }
  }

  Future<Map<String, dynamic>> getMotoristaContext() async {
    final url = Uri.parse('${await _baseUrl()}/motoristas/context');

    final response = await http.get(url, headers: await _headers());

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'];
    }

    throw Exception('Erro ${response.statusCode} ao carregar contexto');
  }

  Future<List<dynamic>> buscarCidadaos(String busca) async {
    final url = Uri.parse('${await _baseUrl()}/common/cidadaos?busca=$busca');

    final response = await http.get(url, headers: await _headers());

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data'] as List<dynamic>;
    }

    throw Exception('Erro ${response.statusCode} ao buscar cidadãos');
  }
}
