import 'dart:typed_data';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/apoiador_produto.dart';
import '../models/empresa.dart';

class FirebaseService {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // --- PRODUTOS (Catálogo Global) ---
  Future<void> salvarProduto(String codigoBarras, String nome, {Uint8List? imageBytes}) async {
    String? fotoUrl;
    if (imageBytes != null) {
      final ref = _storage.ref().child('imagens/produtos/$codigoBarras.jpg');
      final uploadTask = await ref.putData(imageBytes, SettableMetadata(contentType: 'image/jpeg'));
      fotoUrl = await uploadTask.ref.getDownloadURL();
    }

    // Salva como objeto contendo nome e foto opcional, ou string se preferir.
    // Conforme especificação: /produtos/{codigoBarras} pode ser String ou Objeto.
    // Vamos salvar um mapa com 'nome' e 'foto' para suportar imagens perfeitamente.
    final Map<String, dynamic> data = {'nome': nome};
    if (fotoUrl != null) {
      data['foto'] = fotoUrl;
    }
    await _dbRef.child('produtos/$codigoBarras').set(data);

    // Se o produto estava em /semcadastro, removemos de lá
    await _dbRef.child('semcadastro/$codigoBarras').remove();
  }

  Future<void> excluirProduto(String codigoBarras) async {
    await _dbRef.child('produtos/$codigoBarras').remove();
    try {
      await _storage.ref().child('imagens/produtos/$codigoBarras.jpg').delete();
    } catch (_) {}
  }

  // --- APOIADORES / COMÉRCIOS ---
  Future<List<String>> listarComercios() async {
    final snapshot = await _dbRef.child('apoiadores').get();
    if (!snapshot.exists || snapshot.value == null) return [];
    final map = snapshot.value as Map<dynamic, dynamic>;
    // Filtra nós que não são 'compartilhado'
    final comercios = map.keys
        .where((k) => k.toString() != 'compartilhado')
        .map((k) => k.toString())
        .toList();
    comercios.sort();
    return comercios;
  }

  Future<List<ApoiadorProduto>> listarProdutosApoiador(String comercio) async {
    final snapshot = await _dbRef.child('apoiadores/$comercio/produtos').get();
    if (!snapshot.exists || snapshot.value == null) return [];
    final map = snapshot.value as Map<dynamic, dynamic>;
    List<ApoiadorProduto> lista = [];
    map.forEach((key, value) {
      if (value is Map) {
        lista.add(ApoiadorProduto.fromMap(key.toString(), comercio, value));
      }
    });
    return lista;
  }

  Future<void> salvarProdutoApoiador(String comercio, ApoiadorProduto produto, {Uint8List? imageBytes}) async {
    String? fotoUrl = produto.foto;
    if (imageBytes != null) {
      final pushKey = produto.pushId.isEmpty ? _dbRef.child('apoiadores/$comercio/produtos').push().key! : produto.pushId;
      final ref = _storage.ref().child('imagens/apoiadores/produtos/${comercio}_$pushKey.jpg');
      final uploadTask = await ref.putData(imageBytes, SettableMetadata(contentType: 'image/jpeg'));
      fotoUrl = await uploadTask.ref.getDownloadURL();
    }

    final prodRef = produto.pushId.isEmpty
        ? _dbRef.child('apoiadores/$comercio/produtos').push()
        : _dbRef.child('apoiadores/$comercio/produtos/${produto.pushId}');

    final Map<String, dynamic> data = {
      'cb': produto.cb,
      'nome': produto.nome,
      'detalhe': produto.detalhe,
      'valor': produto.valor,
    };
    if (fotoUrl != null) {
      data['foto'] = fotoUrl;
    }
    await prodRef.set(data);
  }

  Future<void> excluirProdutoApoiador(String comercio, String pushId) async {
    await _dbRef.child('apoiadores/$comercio/produtos/$pushId').remove();
  }

  Future<void> salvarLogoComercio(String comercio, Uint8List imageBytes) async {
    final ref = _storage.ref().child('imagens/apoiadores/logos/$comercio.png');
    await ref.putData(imageBytes, SettableMetadata(contentType: 'image/png'));
  }

  // --- SEM CADASTRO ---
  Future<Map<String, String>> listarSemCadastro() async {
    final snapshot = await _dbRef.child('semcadastro').get();
    if (!snapshot.exists || snapshot.value == null) return {};
    final map = snapshot.value as Map<dynamic, dynamic>;
    Map<String, String> result = {};
    map.forEach((key, value) {
      result[key.toString()] = value.toString();
    });
    return result;
  }

  Future<void> removerSemCadastro(String codigoBarras) async {
    await _dbRef.child('semcadastro/$codigoBarras').remove();
  }

  // --- EMPRESAS / FABRICANTES ---
  Future<List<Empresa>> listarEmpresas() async {
    final snapshot = await _dbRef.child('empresas').get();
    if (!snapshot.exists || snapshot.value == null) return [];
    final map = snapshot.value as Map<dynamic, dynamic>;
    List<Empresa> lista = [];
    map.forEach((key, value) {
      if (value is Map) {
        lista.add(Empresa.fromMap(key.toString(), value));
      }
    });
    return lista;
  }

  Future<void> salvarEmpresa(Empresa empresa) async {
    await _dbRef.child('empresas/${empresa.nomeEmpresa}').set(empresa.toMap());
  }

  Future<void> excluirEmpresa(String nomeEmpresa) async {
    await _dbRef.child('empresas/$nomeEmpresa').remove();
  }
}
