import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../controllers/contato_controller.dart';
import '../models/contato.dart';
import 'mapa_page.dart'; // Importa a página do mapa

class ContatosPage extends StatefulWidget {
  const ContatosPage({super.key});

  @override
  State<ContatosPage> createState() => _ContatosPageState();
}

class _ContatosPageState extends State<ContatosPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  
  final ContatoController _controller = ContatoController();
  Contato? _contatoSelecionado;

  void _atualizarLista() {
    setState(() {});
  }

  // Função que abre o mapa e aguarda o retorno da localização
  void _abrirMapaParaSelecionar() async {
    final LatLng? resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MapaPage(modoSelecao: true), // Abre em modo seleção
      ),
    );

    if (resultado != null) {
      // Preenche os campos automaticamente com o que foi escolhido no mapa
      setState(() {
        _latController.text = resultado.latitude.toString();
        _lngController.text = resultado.longitude.toString();
      });
    }
  }

  void _salvar() async {
    if (_formKey.currentState!.validate()) {
      bool sucesso = await _controller.salvarContato(
        id: _contatoSelecionado?.id,
        nome: _nomeController.text.trim(),
        email: _emailController.text.trim(),
        lat: double.parse(_latController.text),
        lng: double.parse(_lngController.text),
      );

      if (sucesso) {
        _nomeController.clear();
        _emailController.clear();
        _latController.clear();
        _lngController.clear();
        setState(() => _contatoSelecionado = null);
        _atualizarLista();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Salvo com sucesso!')));
      }
    }
  }

  void _prepararEdicao(Contato contato) {
    setState(() {
      _contatoSelecionado = contato;
      _nomeController.text = contato.nome;
      _emailController.text = contato.email;
      _latController.text = contato.latitude.toString();
      _lngController.text = contato.longitude.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gerenciar Contatos'), backgroundColor: Colors.blue.shade100),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(controller: _nomeController, decoration: const InputDecoration(labelText: 'Nome'), validator: (v) => v!.isEmpty ? 'Insira o nome' : null),
                  TextFormField(controller: _emailController, decoration: const InputDecoration(labelText: 'E-mail'), validator: (v) => v!.isEmpty ? 'Insira o e-mail' : null),
                  
                  const SizedBox(height: 12),
                  
                  // BOTÃO SOLICITADO: Marcar Localização no Mapa
                  ElevatedButton.icon(
                    onPressed: _abrirMapaParaSelecionar,
                    icon: const Icon(Icons.location_on, color: Colors.red),
                    label: const Text('Marcar Localização no Mapa'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade200,
                      foregroundColor: Colors.black,
                    ),
                  ),
                  
                  // Campos de coordenadas agora são apenas para leitura (preenchidos via mapa)
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _latController, 
                          readOnly: true, // Bloqueia digitação manual
                          decoration: const InputDecoration(labelText: 'Latitude', hintText: 'Clique no botão acima'), 
                          validator: (v) => v!.isEmpty ? 'Selecione no mapa' : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _lngController, 
                          readOnly: true, // Bloqueia digitação manual
                          decoration: const InputDecoration(labelText: 'Longitude', hintText: 'Clique no botão acima'), 
                          validator: (v) => v!.isEmpty ? 'Selecione no mapa' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(onPressed: _salvar, child: Text(_contatoSelecionado == null ? 'Salvar' : 'Atualizar')),
                      if (_contatoSelecionado != null) TextButton(onPressed: () => setState(() { _contatoSelecionado = null; _nomeController.clear(); _emailController.clear(); _latController.clear(); _lngController.clear(); }), child: const Text('Cancelar'))
                    ],
                  )
                ],
              ),
            ),
            const Divider(height: 20),
            Expanded(
              child: FutureBuilder<List<Contato>>(
                future: _controller.buscarContatos(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                  if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('Nenhum contato cadastrado.'));

                  return ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      final contato = snapshot.data![index];
                      return Card(
                        child: ListTile(
                          title: Text(contato.nome),
                          subtitle: Text("${contato.email}\nLat: ${contato.latitude}, Lng: ${contato.longitude}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _prepararEdicao(contato)),
                              IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () async { await _controller.excluirContato(contato.id!); _atualizarLista(); }),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}