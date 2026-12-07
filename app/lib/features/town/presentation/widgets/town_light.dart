import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/town.dart';

/// How strongly an area's lit art shows over its dark art, 0 to 1: dark
/// while locked, a faint glow once open, full when all 24 bulbs are lit.
double areaLight(ChapterArea area) => area.isOpen
    ? TownLook.litFloor + (1 - TownLook.litFloor) * area.lightShare
    : 0;
