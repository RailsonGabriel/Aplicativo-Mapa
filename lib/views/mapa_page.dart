import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // Import normalizado sem o hide
import '../controllers/contato_controller.dart';
import '../models/contato.dart';

class MapaPage extends StatefulWidget {
  final bool modoSelecao; // Quando true, serve para o cadastro capturar coordenadas

  const MapaPage({super.key, this.modoSelecao = false});

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  late GoogleMapController mapController;
  final ContatoController _contatoController = ContatoController();
  Set<Marker> _marcadores = {};
  
  LatLng? _posicaoSelecionada;
  final LatLng _posicaoInicial = const LatLng(-5.088544, -42.811238); // Foco em Teresina

  @override
  void initState() {
    super.initState();
    if (widget.modoSelecao) {
      _inicializarModoSelecao();
    } else {
      _carregarMarcadoresDosContatos();
    }
  }

  void _inicializarModoSelecao() {
    setState(() {
      _marcadores = {
        Marker(
          markerId: const MarkerId('DICA_SELECAO'),
          position: _posicaoInicial,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: "Toque no mapa para escolher o ponto"),
        )
      };
    });
  }

  Future<void> _carregarMarcadoresDosContatos() async {
    List<Contato> listaContatos = await _contatoController.buscarContatos();
    Set<Marker> novosMarcadores = {};

    novosMarcadores.add(
      Marker(
        markerId: const MarkerId('MINHA_LOCALIZACAO'),
        position: _posicaoInicial,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: const InfoWindow(title: "Sua Localização Atual"),
      ),
    );

    for (var contato in listaContatos) {
      novosMarcadores.add(
        Marker(
          markerId: MarkerId('contato_${contato.id}'),
          position: LatLng(contato.latitude, contato.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
          infoWindow: InfoWindow(
            title: contato.nome,
            snippet: contato.email, // CORRIGIDO: Modificado de subtitle para snippet
            onTap: () {
              _exibirDadosCadastrais(contato);
            },
          ),
        ),
      );
    }

    setState(() {
      _marcadores = novosMarcadores;
    });
  }

  void _aoTocarNoMapa(LatLng posicao) {
    if (!widget.modoSelecao) return;

    setState(() {
      _posicaoSelecionada = posicao;
      _marcadores = {
        Marker(
          markerId: const MarkerId('LOCAL_SELECIONADO'),
          position: posicao,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: "Local Selecionado"),
        )
      };
    });
  }

  void _exibirDadosCadastrais(Contato contato) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.person, color: Colors.green),
            const SizedBox(width: 10),
            Text(contato.nome),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("📧 E-mail: ${contato.email}"),
            const SizedBox(height: 6),
            Text("📍 Latitude: ${contato.latitude}"),
            Text("📍 Longitude: ${contato.longitude}"),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar'))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.modoSelecao ? 'Selecione no Mapa' : 'Mapa de Contatos'), 
        backgroundColor: Colors.green[700], 
        foregroundColor: Colors.white,
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: _posicaoInicial, zoom: 13.5),
        markers: _marcadores,
        onTap: _aoTocarNoMapa,
        onMapCreated: (controller) => mapController = controller,
      ),
      floatingActionButton: widget.modoSelecao && _posicaoSelecionada != null
          ? FloatingActionButton.extended(
              backgroundColor: Colors.green[700],
              foregroundColor: Colors.white,
              icon: const Icon(Icons.check),
              label: const Text('Confirmar Localização'),
              onPressed: () => Navigator.pop(context, _posicaoSelecionada),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}