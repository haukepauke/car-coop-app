import 'package:flutter/material.dart';

/// Original illustrations from the web application's Paper theme.
enum PaperArt {
  trip('trip'),
  receipt('receipt'),
  parking('parking'),
  megaphone('megaphone'),
  wallet('wallet'),
  calendar('calendar'),
  speedometer('speedometer'),
  tuktuk('tuktuk'),
  pigeonGlasses('pigeon-glasses'),
  pigeonEnvelope('pigeon-envelope'),
  pigeonSleeping('pigeon-sleeping'),
  pigeonWrench('pigeon-wrench'),
  pigeonMap('pigeon-map'),
  pigeonCelebrating('pigeon-celebrating');

  const PaperArt(this.name);
  final String name;

  Widget image(double size) => Image.asset(
    'assets/paper/$name.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

/// Font Awesome Free 7.2.0 Solid, as used for web controls.
abstract final class PaperIcons {
  static const arrowLeft = IconData(0xf060, fontFamily: 'FontAwesomeSolid');
  static const arrowRight = IconData(0xf061, fontFamily: 'FontAwesomeSolid');
  static const arrowUpRightFromSquare = IconData(0xf08e, fontFamily: 'FontAwesomeSolid');
  static const bars = IconData(0xf0c9, fontFamily: 'FontAwesomeSolid');
  static const bolt = IconData(0xf0e7, fontFamily: 'FontAwesomeSolid');
  static const bookOpen = IconData(0xf518, fontFamily: 'FontAwesomeSolid');
  static const calendarDay = IconData(0xf783, fontFamily: 'FontAwesomeSolid');
  static const calendarDays = IconData(0xf073, fontFamily: 'FontAwesomeSolid');
  static const car = IconData(0xf1b9, fontFamily: 'FontAwesomeSolid');
  static const caretDown = IconData(0xf0d7, fontFamily: 'FontAwesomeSolid');
  static const chevronLeft = IconData(0xf053, fontFamily: 'FontAwesomeSolid');
  static const chevronRight = IconData(0xf054, fontFamily: 'FontAwesomeSolid');
  static const circleExclamation = IconData(0xf06a, fontFamily: 'FontAwesomeSolid');
  static const circlePlus = IconData(0xf055, fontFamily: 'FontAwesomeSolid');
  static const clock = IconData(0xf017, fontFamily: 'FontAwesomeSolid');
  static const envelope = IconData(0xf0e0, fontFamily: 'FontAwesomeSolid');
  static const euroSign = IconData(0xf153, fontFamily: 'FontAwesomeSolid');
  static const eye = IconData(0xf06e, fontFamily: 'FontAwesomeSolid');
  static const eyeSlash = IconData(0xf070, fontFamily: 'FontAwesomeSolid');
  static const fileCircleXmark = IconData(0xe5a1, fontFamily: 'FontAwesomeSolid');
  static const gear = IconData(0xf013, fontFamily: 'FontAwesomeSolid');
  static const globe = IconData(0xf0ac, fontFamily: 'FontAwesomeSolid');
  static const images = IconData(0xf302, fontFamily: 'FontAwesomeSolid');
  static const link = IconData(0xf0c1, fontFamily: 'FontAwesomeSolid');
  static const list = IconData(0xf03a, fontFamily: 'FontAwesomeSolid');
  static const locationCrosshairs = IconData(0xf601, fontFamily: 'FontAwesomeSolid');
  static const locationDot = IconData(0xf3c5, fontFamily: 'FontAwesomeSolid');
  static const lock = IconData(0xf023, fontFamily: 'FontAwesomeSolid');
  static const moon = IconData(0xf186, fontFamily: 'FontAwesomeSolid');
  static const penToSquare = IconData(0xf044, fontFamily: 'FontAwesomeSolid');
  static const personWalking = IconData(0xf554, fontFamily: 'FontAwesomeSolid');
  static const plus = IconData(0x2b, fontFamily: 'FontAwesomeSolid');
  static const rightFromBracket = IconData(0xf2f5, fontFamily: 'FontAwesomeSolid');
  static const route = IconData(0xf4d7, fontFamily: 'FontAwesomeSolid');
  static const thumbtack = IconData(0xf08d, fontFamily: 'FontAwesomeSolid');
  static const triangleExclamation = IconData(0xf071, fontFamily: 'FontAwesomeSolid');
  static const user = IconData(0xf007, fontFamily: 'FontAwesomeSolid');
  static const xmark = IconData(0xf00d, fontFamily: 'FontAwesomeSolid');
}
