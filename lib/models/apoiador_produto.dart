class ApoiadorProduto {
  final String pushId;
  final String comercio;
  final String cb;
  final String nome;
  final String detalhe;
  final String valor;
  final String? foto;

  ApoiadorProduto({
    required this.pushId,
    required this.comercio,
    required this.cb,
    required this.nome,
    required this.detalhe,
    required this.valor,
    this.foto,
  });

  factory ApoiadorProduto.fromMap(String pushId, String comercio, Map<dynamic, dynamic> map) {
    return ApoiadorProduto(
      pushId: pushId,
      comercio: comercio,
      cb: map['cb']?.toString() ?? '',
      nome: map['nome']?.toString() ?? '',
      detalhe: map['detalhe']?.toString() ?? '',
      valor: map['valor']?.toString() ?? '0.00',
      foto: map['foto']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cb': cb,
      'nome': nome,
      'detalhe': detalhe,
      'valor': valor,
      if (foto != null) 'foto': foto,
    };
  }
}
