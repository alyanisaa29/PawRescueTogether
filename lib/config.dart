import 'package:geolocator/geolocator.dart';

const baseUrl = String.fromEnvironment('PAW_API_URL');

Future<Position> getRescueLocation() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw StateError('Turn on location services and tap Refresh');
  }

  var permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission != LocationPermission.whileInUse &&
      permission != LocationPermission.always) {
    throw StateError('Allow location access in Settings and tap Refresh');
  }

  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 20),
    ),
  );
}
