import 'package:material_ui/material_ui.dart';
import 'package:vector_graphics/vector_graphics.dart';

/// A piece of compiled SVG art filling the box it is given.
class SvgArt extends StatelessWidget {
  const SvgArt(this.asset, {super.key, this.width, this.height});

  final String asset;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => VectorGraphic(
    loader: AssetBytesLoader(asset),
    width: width,
    height: height,
    fit: BoxFit.fill,
    excludeFromSemantics: true,
  );
}
