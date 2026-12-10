import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/constantes.dart';

class MapaView extends StatefulWidget {
  const MapaView({super.key});

  @override
  State<MapaView> createState() => _MapaViewState();
}

class _MapaViewState extends State<MapaView> {
  GoogleMapController? _mapController;
  LatLng? _posicaoAtual;
  bool _carregandoLocalizacao = false;
  String? _erroLocalizacao;

  @override
  void initState() {
    super.initState();
    _carregarLocalizacao();
  }

  Future<void> _carregarLocalizacao() async {
    if (_carregandoLocalizacao) {
      return;
    }
    setState(() {
      _carregandoLocalizacao = true;
      _erroLocalizacao = null;
    });
    try {
      final servicoAtivo = await Geolocator.isLocationServiceEnabled();
      if (!servicoAtivo) {
        throw Exception('Ative a localização do dispositivo.');
      }
      var permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }
      if (permissao == LocationPermission.denied) {
        throw Exception('Permissão de localização negada.');
      }
      if (permissao == LocationPermission.deniedForever) {
        throw Exception(
          'Permissão negada permanentemente. Abra as configurações.',
        );
      }
      final posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _posicaoAtual = LatLng(posicao.latitude, posicao.longitude);
        _carregandoLocalizacao = false;
      });
    } catch (erro) {
      if (!mounted) {
        return;
      }
      setState(() {
        _erroLocalizacao = erro.toString().replaceFirst('Exception: ', '');
        _carregandoLocalizacao = false;
      });
    }
  }

  Future<void> _irParaMinhaLocalizacao() async {
    if (_posicaoAtual == null) {
      await _carregarLocalizacao();
    }
    if (!mounted || _posicaoAtual == null) {
      return;
    }
    await _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_posicaoAtual!, 16),
    );
  }

  Future<void> _abrirConfiguracoes() async {
    await Geolocator.openAppSettings();
  }

  Future<void> _abrirRota() async {
    final abriu = await launchUrl(
      Uri.parse(urlRotaGoogleMaps),
      mode: LaunchMode.externalApplication,
    );
    if (!abriu && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o mapa.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(latitudeIfpi, longitudeIfpi),
              zoom: zoomIfpi,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
            },
            markers: {
              Marker(
                markerId: const MarkerId('ifpi'),
                position: const LatLng(latitudeIfpi, longitudeIfpi),
                infoWindow: const InfoWindow(
                  title: 'Ponto de retirada',
                  snippet: 'IFPI - Recepção',
                ),
              ),
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapType: MapType.normal,
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x20000000),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: corPrincipal),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Ponto de retirada',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    empresaRetirada,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const Text(setorRetirada),
                  const Text(enderecoRetirada),
                  const Text(
                    horarioRetirada,
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  if (_erroLocalizacao != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _erroLocalizacao!,
                      style: const TextStyle(fontSize: 12, color: corPerdido),
                    ),
                    TextButton(
                      onPressed: _abrirConfiguracoes,
                      child: const Text('Abrir configurações'),
                    ),
                  ],
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _irParaMinhaLocalizacao,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Minha localização'),
                  ),
                  const SizedBox(height: 6),
                  ElevatedButton.icon(
                    onPressed: _abrirRota,
                    icon: const Icon(Icons.directions),
                    label: const Text('Abrir rota no Google Maps'),
                  ),
                ],
              ),
            ),
          ),
          if (_carregandoLocalizacao)
            const Positioned(
              top: 12,
              right: 12,
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
