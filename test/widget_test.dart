import 'package:flutter_test/flutter_test.dart';

import 'package:achei_ifsp/models/objeto_model.dart';

void main() {
  test('ObjetoModel.fromMap aplica valores padrão', () {
    final objeto = ObjetoModel.fromMap({'titulo': 'Garrafa'}, 'abc');

    expect(objeto.id, 'abc');
    expect(objeto.titulo, 'Garrafa');
    expect(objeto.status, 'ativo');
    expect(objeto.descricao, '');
  });
}
