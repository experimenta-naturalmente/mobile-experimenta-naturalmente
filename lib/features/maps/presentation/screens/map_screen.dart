import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:turismo_rural_frontend/core/services/maps/maps.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final Future<Widget> _mapFuture;

  @override
  void initState() {
    super.initState();
    _mapFuture = context.read<IMapsService>().buildMap(const {});
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _mapFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(
            child: Text('Erro ao carregar o mapa.'),
          );
        }
        return snapshot.data ?? const SizedBox.shrink();
      },
    );
  }
}
