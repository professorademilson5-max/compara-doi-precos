class Empresa {
  final String nomeEmpresa;
  final String nome;
  final String cep;
  final String cidade;
  final String cnpj;
  final String email;
  final String endereco;
  final String industria;
  final String outros;
  final String produzido;
  final String quimico;
  final String sac;
  final String site;

  Empresa({
    required this.nomeEmpresa,
    required this.nome,
    required this.cep,
    required this.cidade,
    required this.cnpj,
    required this.email,
    required this.endereco,
    required this.industria,
    required this.outros,
    required this.produzido,
    required this.quimico,
    required this.sac,
    required this.site,
  });

  factory Empresa.fromMap(String nomeEmpresa, Map<dynamic, dynamic> map) {
    return Empresa(
      nomeEmpresa: nomeEmpresa,
      nome: map['nome']?.toString() ?? nomeEmpresa,
      cep: map['cep']?.toString() ?? '',
      cidade: map['cidade']?.toString() ?? '',
      cnpj: map['cnpj']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      endereco: map['endereco']?.toString() ?? '',
      industria: map['industria']?.toString() ?? '',
      outros: map['outros']?.toString() ?? '',
      produzido: map['produzido']?.toString() ?? '',
      quimico: map['quimico']?.toString() ?? '',
      sac: map['sac']?.toString() ?? '',
      site: map['site']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'cep': cep,
      'cidade': cidade,
      'cnpj': cnpj,
      'email': email,
      'endereco': endereco,
      'industria': industria,
      'outros': outros,
      'produzido': produzido,
      'quimico': quimico,
      'sac': sac,
      'site': site,
    };
  }
}
