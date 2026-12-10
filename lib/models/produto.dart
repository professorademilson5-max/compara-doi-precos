class Produto {
  final String codigoBarras;
  final String nome;
  final String? fotoUrl;

  Produto({
    required this.codigoBarras,
    required this.nome,
    this.fotoUrl,
  });

  factory Produto.fromMap(String codigoBarras, dynamic value) {
    if (value is String) {
      return Produto(codigoBarras: codigoBarras, nome: value);
    } else if (value is Map) {
      return Produto(
        codigoBarras: codigoBarras,
        nome: value['nome']?.toString() ?? '',
        fotoUrl: value['foto']?.toString() ?? value['fotoUrl']?.toString(),
      );
    }
    return Produto(codigoBarras: codigoBarras, nome: value.toString());
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      if (fotoUrl != null) 'foto': fotoUrl,
    };
  }
}
