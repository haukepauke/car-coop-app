# Paper theme assets

The splash uses the 1170 × 585 mobile banner from car-coop-website/themes/oxygen/images/banners/tuktuk-city-comic-c9ace8402b1f/1170.webp. The other illustrations in `paper/` are the original PNGs from `assets/static/paper/` in the [Car Coop server](https://github.com/haukepauke/car-coop). The color, typography and layout reference is `assets/styles/paper.css`.

Android 12 and newer show the miniature postcard. Earlier versions show the complete illustration. Flutter expands the matching artwork after the images load. Keep Android disabled in `flutter_native_splash` to preserve the custom themes. Regenerate the Android images and transition preview with `flutter test tool/render_launch.dart` when the artwork or layout changes.

The fonts in `fonts/` load from the app bundle. Fraunces and Open Sans use the web app’s Latin and extended Latin subsets. Each WOFF2 was saved as a standalone TTF with fontTools by setting `TTFont.flavor` to `None` before saving. Keep the extended families in the fallback lists for Polish and other accented text. The control icons use Font Awesome Free 7.2.0 Solid from the web app’s Font Awesome package. Keep the OFL notices with the fonts.

The Android launcher uses the front-facing tuk-tuk from `car-coop-website/themes/oxygen/images/tuktuk-512.png`. The adaptive layers live in `android/app/src/main/res`. Keep the foreground centered inside the 66 dp safe circle on the 108 dp canvas. The monochrome vector supplies the silhouette for themed icons.

Run `node docs/tuktuk-icon/preview.cjs` with `rsvg-convert` installed to regenerate the five legacy Android icon sizes and preview after changing the layers.

These commands regenerate the iOS icon and splash assets only.

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
