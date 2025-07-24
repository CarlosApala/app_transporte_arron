import 'dart:async';
import 'dart:ui' as ui;

import 'package:app_transporte/presentation/bloc/gps_bloc/gps_bloc.dart';
import 'package:app_transporte/presentation/bloc/gps_bloc/gps_event.dart';
import 'package:app_transporte/presentation/bloc/gps_bloc/gps_state.dart';
import 'package:app_transporte/services/location_service.dart';
import 'package:app_transporte/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:permission_handler/permission_handler.dart';
import 'package:gif/gif.dart';

class InicioTab extends StatefulWidget {
  const InicioTab({super.key});

  @override
  State<InicioTab> createState() => _InicioTabState();
}

class _InicioTabState extends State<InicioTab>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  MapboxMap? mapboxMap;
  bool _isLoading = true;
  bool _locationEnabled = false;
  double? _heading;
  Position? _currentPosition;

  String _ubicacion = "Obteniendo ubicación...";
  geo.Position? posicionUsuario;
  StreamSubscription<CompassEvent>? _compassSubscription;

  PointAnnotation? userLocationAnnotation;
  PointAnnotationManager? pointAnnotationManager;
  late GifController _gifController;
  Uint8List? circleBearing;
  Uint8List? rotaImg;

  /* Future<void> _checkPermissions() async {
      setState(() => _isLoading = true);

      final serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isLoading = false;
          _locationEnabled = false;
        });
        return;
      }

      geo.LocationPermission permission = await geo.Geolocator.checkPermission();
      if (permission == geo.LocationPermission.denied) {
        permission = await geo.Geolocator.requestPermission();
        if (permission == geo.LocationPermission.denied) {
          setState(() {
            _isLoading = false;
            _locationEnabled = false;
          });
          return;
        }
      }

      if (permission == geo.LocationPermission.deniedForever) {
        setState(() {
          _isLoading = false;
          _locationEnabled = false;
        });
        _showPermissionSettingsDialog();
        return;
      }

      setState(() => _locationEnabled = true);
      _getCurrentLocation();
    } */

  void _initCompass() {
    _compassSubscription = FlutterCompass.events?.listen((event) {
      setState(() {
        _heading = event.heading;
      });
    });
  }

  /* Future<void> _getCurrentLocation() async {
    try {
      final position = await geo.Geolocator.getCurrentPosition(
        desiredAccuracy: geo.LocationAccuracy.high,
      );
      setState(() {
        posicionUsuario = position;
        _isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al obtener ubicación: ${e.toString()}')),
      );
    }
  } */

  /* Future<void> _showPermissionSettingsDialog() async {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Permisos requeridos'),
            content: const Text(
              'Esta aplicación necesita acceso a tu ubicación para funcionar correctamente. '
              'Por favor, habilita los permisos en la configuración del dispositivo.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () async {
                  await openAppSettings();
                  Navigator.pop(context);
                  _checkPermissions(); // Revisar permisos nuevamente
                },
                child: const Text('Abrir configuración'),
              ),
            ],
          ),
    );
  } */

  Future<Uint8List> rotateAndChangeColor(
    Uint8List imageData,
    double angle,
    Color color,
  ) async {
    // Cargar la imagen
    ui.Codec codec = await ui.instantiateImageCodec(imageData);
    ui.FrameInfo frame = await codec.getNextFrame();
    ui.Image image = frame.image;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint();

    final center = Offset(image.width / 2, image.height / 2);

    // Rotar la imagen
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle * (3.1415927 / 180)); // Convertir grados a radianes
    canvas.translate(-center.dx, -center.dy);

    // Dibujar la imagen original
    canvas.drawImage(image, Offset.zero, paint);

    // Aplicar color usando BlendMode.srcATop
    paint.colorFilter = ColorFilter.mode(color, BlendMode.srcATop);
    canvas.drawImage(image, Offset.zero, paint);

    final picture = recorder.endRecording();
    final transformedImage = await picture.toImage(image.width, image.height);
    final byteData = await transformedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );

    return byteData!.buffer.asUint8List();
  }

  Future<Uint8List> createCircleImage(Color color, double size) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromPoints(Offset(0, 0), Offset(size, size)),
    );

    final paint = Paint()..color = color;

    canvas.drawCircle(Offset(size / 2, size / 2), size / 2, paint);

    final picture = recorder.endRecording();

    final img = await picture.toImage(size.toInt(), size.toInt());

    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

    return byteData!.buffer.asUint8List();
  }

  Future<void> _incioMarker(String assets) async {
    final CameraState? cameraState = await mapboxMap!.getCameraState();
    if (cameraState == null) return;

    final PointAnnotationManager pointAnnotationManager =
        await mapboxMap!.annotations.createPointAnnotationManager();

    // Cargar la imagen del asset
    final ByteData byteData = await rootBundle.load(assets);
    final Uint8List imageData = byteData.buffer.asUint8List();

    // Obtener la posición del centro de la cámara
    double lat = cameraState.center.coordinates.lat.toDouble();
    double lng = cameraState.center.coordinates.lng.toDouble();
    List<double> iconOffset = [0.0, -10.0];

    // Crear nuevo marcador
    PointAnnotationOptions pointAnnotationOptions = PointAnnotationOptions(
      geometry: Point(coordinates: Position(lng, lat)),
      image: imageData,
      iconSize: 2,
      iconOffset: iconOffset,
    );

    PointAnnotation nuevoMarcador = await pointAnnotationManager.create(
      pointAnnotationOptions,
    );
  }

  Future<void> inicalizar() async {
    circleBearing = await createCircleImage(
      const ui.Color.fromARGB(99, 167, 230, 198),
      100,
    );

    final ByteData byteCompass = await rootBundle.load(
      'assets/navigation3.png',
    );
    final Uint8List imgCompas = byteCompass.buffer.asUint8List();
    rotaImg = await rotateAndChangeColor(
      imgCompas,
      -40,
      const ui.Color.fromARGB(255, 8, 122, 88),
    );
  }

  /* Future<geo.Position> obtenerUbicacionActual() async {
    bool servicioHabilitado;
    geo.LocationPermission permiso;

    // Verificar si el servicio de ubicación está habilitado
    servicioHabilitado = await geo.Geolocator.isLocationServiceEnabled();
    if (!servicioHabilitado) {
      // El servicio de ubicación está deshabilitado
      throw Exception('Los servicios de ubicación están desactivados.');
    }

    // Verificar permisos
    permiso = await geo.Geolocator.checkPermission();
    if (permiso == geo.LocationPermission.denied) {
      permiso = await geo.Geolocator.requestPermission();
      if (permiso == geo.LocationPermission.denied) {
        // Permiso denegado
        throw Exception('Los permisos de ubicación fueron denegados');
      }
    }

    if (permiso == geo.LocationPermission.deniedForever) {
      throw Exception(
        'Los permisos de ubicación están denegados permanentemente.',
      );
    }

    return await geo.Geolocator.getCurrentPosition(
      desiredAccuracy: geo.LocationAccuracy.high,
    );
  } */

  @override
  void initState() {
    _obtenerUbicacion();
    inicalizar();
    LocationService.checkPermissions(context).then((habilitado) {
      if (habilitado) {
        LocationService.getCurrentLocation().then((posicion) {
          setState(() {
            posicionUsuario = posicion;
          });
        });
      }
    });

    _initCompass();
    context.read<GpsBloc>().add(ObtenerUbicacionEvent());

    _gifController = GifController(vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _gifController.repeat(min: 0, max: 1, period: const Duration(seconds: 2));
    });

    super.initState();
  }

  final colors = [Colors.amber, Colors.black, Colors.blue];

  Future<void> _obtenerUbicacion() async {
    // Verificar si los permisos están otorgados
    geo.LocationPermission permission =
        await geo.Geolocator.requestPermission();

    if (permission == geo.LocationPermission.denied ||
        permission == geo.LocationPermission.deniedForever) {
      setState(() {
        _ubicacion = "Permiso de ubicación denegado";
      });
    } else {
      // Obtener la ubicación del usuario
      try {
        posicionUsuario ??= await geo.Geolocator.getCurrentPosition(
          desiredAccuracy: geo.LocationAccuracy.bestForNavigation,
        );

        final cameraOptions = CameraOptions(
          zoom: 14,
          center: Point(
            coordinates: Position(
              posicionUsuario!.longitude,
              posicionUsuario!.latitude,
            ),
          ),
        );
        final animations = MapAnimationOptions(duration: 1500, startDelay: 0);
        mapboxMap!.easeTo(cameraOptions, animations);

        final ByteData byteCompass = await rootBundle.load(
          'assets/navigation3.png',
        );
        final Uint8List imgCompas = byteCompass.buffer.asUint8List();
        final Uint8List rotaImg = await rotateAndChangeColor(
          imgCompas,
          -40,
          const ui.Color.fromARGB(255, 8, 122, 88),
        );
        final Uint8List circleBearing = await createCircleImage(
          const ui.Color.fromARGB(99, 167, 230, 198),
          100,
        );
        mapboxMap!.location.updateSettings(
          LocationComponentSettings(
            accuracyRingBorderColor: Colors.amber.value,
            enabled: true,
            puckBearingEnabled: true,
            locationPuck: LocationPuck(
              locationPuck2D: DefaultLocationPuck2D(
                topImage: rotaImg,
                shadowImage: circleBearing,
              ),
            ),
          ),
        );
      } catch (e) {
        setState(() {
          _ubicacion = "Error al obtener la ubicación: $e";
          print(_ubicacion);
        });
      }
    }
  }

  @override
  void dispose() {
    _gifController.dispose();

    _compassSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Conductores',
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w500),
        ),

        centerTitle: true,
      ),
      //endDrawer: EndDrawerCustom(), se mantiene oculto hasta avanzar a la segunda fase
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            const SizedBox(height: 10),

            const SizedBox(height: 10),
            Expanded(
              child: BlocBuilder<GpsBloc, GpsState>(
                builder: (context, state) {
                  if (state is GpsInitial) {
                    geo.Position? posicion = state.position;
                    if (posicion != null) {
                      mapboxMap!.flyTo(
                        CameraOptions(
                          center: Point(
                            coordinates: Position(
                              posicion.longitude,
                              posicion.latitude,
                            ),
                          ),
                          zoom: 12,
                        ),
                        MapAnimationOptions(duration: 1500),
                      );
                    }

                    return MapaCentral(
                      onMapCreated: (controller) {
                        mapboxMap = controller;
                        mapboxMap!.scaleBar.updateSettings(
                          ScaleBarSettings(enabled: false),
                        );
                      },
                      button: Container(
                        height: 50,

                        child: ElevatedButton(
                          style: const ButtonStyle(
                            backgroundColor: WidgetStatePropertyAll(
                              Color(0xFF38BCA7),
                            ),
                          ),
                          onPressed: () async {
                            final CameraState? cameraState =
                                await mapboxMap!.getCameraState();
                            //_incioMarker("assets/location-start.png");
                            double lat_end =
                                cameraState!.center.coordinates.lat.toDouble();
                            double lng_end =
                                cameraState.center.coordinates.lng.toDouble();

                            print("hola");
                          },
                          child: Text(
                            "Buscar Ruta",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      posicionUsuario: _obtenerUbicacion,
                    );
                  }
                  if (state is GpsEnabled) {
                    return MapaCentral(
                      onMapCreated: (controller) {
                        mapboxMap = controller;
                        mapboxMap!.location.updateSettings(
                          LocationComponentSettings(
                            accuracyRingBorderColor: Colors.amber.value,
                            enabled: true,
                            puckBearingEnabled: true,
                            locationPuck: LocationPuck(
                              locationPuck2D: DefaultLocationPuck2D(
                                topImage: rotaImg,
                                shadowImage: circleBearing,
                              ),
                            ),
                          ),
                        );
                        mapboxMap!.scaleBar.updateSettings(
                          ScaleBarSettings(enabled: false),
                        );
                      },
                      button: IconButton(
                        icon: Icon(Icons.search, size: 30),

                        style: const ButtonStyle(
                          backgroundColor: WidgetStatePropertyAll(
                            Color(0xFF38BCA7),
                          ),
                        ),
                        onPressed: () async {
                          final CameraState? cameraState =
                              await mapboxMap!.getCameraState();
                          double lat_end =
                              cameraState!.center.coordinates.lat.toDouble();
                          double lng_end =
                              cameraState.center.coordinates.lng.toDouble();
                          final ok = await LocationService.checkPermissions(
                            context,
                          );
                          if (ok) {
                            final pos =
                                await LocationService.getCurrentLocation();
                            // usar pos...
                          }

                          //rutaDeTrafico
                          Navigator.pushNamed(context, 'rutasOpciones');
                          //Navigator.pushNamed(context, 'rutaDeTrafico');
                        },
                      ),
                      posicionUsuario: _obtenerUbicacion,
                    );
                  }
                  return CircularProgressIndicator();
                },
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return TextField(
      readOnly: true,
      onTap: () => Navigator.pushNamed(context, 'locationScreen'),
      style: const TextStyle(color: AppColors.color4, fontSize: 16),
      decoration: InputDecoration(
        labelText: "Destino",
        prefixIcon: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Image.asset('assets/lupa.png', scale: 3),
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Image.asset('assets/iconmap.png', scale: 2),
        ),
      ),
    );
  }

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}

class CardRutasRapidas extends StatelessWidget {
  const CardRutasRapidas({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2), // Sombra con transparencia
            blurRadius: 4, // Ajusta para más desenfoque
            spreadRadius: 1, // Ajusta para aumentar el área del efecto
          ),
        ],
      ),
    );
  }
}

class MapaCentral extends StatelessWidget {
  bool valor = false;
  MapboxMap? mapboxMap;
  Function(MapboxMap) onMapCreated;
  Function() posicionUsuario;
  Widget button;

  MapaCentral({
    Key? key,
    required this.button,
    required this.onMapCreated,
    required this.posicionUsuario,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: MapWidget(
            styleUri: "mapbox://styles/jose767/cmcfc2ljv00nt01qi44611v2o",
            onMapIdleListener: (event) async {
              final cameraState = await mapboxMap?.getCameraState();
              final center = cameraState?.center;
              if (center != null) {
                print(
                  "Ubicación: \${center.coordinates.lat}, \${center.coordinates.lng}",
                );
              }
            },
            cameraOptions: CameraOptions(
              zoom: 10,
              center: Point(
                coordinates: Position(-63.12053047328967, -17.837096072601838),
              ),
            ),
            onMapCreated: (controller) {
              mapboxMap = controller;
              onMapCreated(controller);
            } /* 
            }, */,
          ),
        ),
        //Positioned(bottom: 10, right: 10, child: button),
        Positioned(
          bottom: 10,
          right: 10,
          child: IconButton(
            style: const ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(Color(0xFF38BCA7)),
            ),
            onPressed: posicionUsuario,
            icon: Image.asset("assets/posicion.png", scale: 2.2),
          ),
        ),
        const Positioned.fill(
          child: Align(
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Color.fromRGBO(1, 153, 153, 0.1),
                ),
                CircleAvatar(
                  radius: 7.5,
                  backgroundColor: Color.fromRGBO(16, 192, 192, 1),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
