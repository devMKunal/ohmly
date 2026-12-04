import 'bootstrap.dart';
import 'core/config/flavor.dart';

/// One entry point. The flavor comes from the build command:
///   flutter run --flavor dev
///   flutter build appbundle --flavor prod
void main() => bootstrap(Flavor.current);
