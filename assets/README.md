# Paper theme assets

The splash uses `paper/berlin.webp`, a portrait illustration based on the website’s Berlin banner and the server’s character avatars. It is encoded at 941 × 1672 pixels. When replacing it, update the source dimensions and the stretchable sky region in `PaperSplash`. The Settings gear comes from `car-coop-website/themes/oxygen/images/car-coop-icons/2.0x/settings.png`. The Handbook, Quick Actions and menu icons are original illustrations made to match that set. The other illustrations in `paper/` are the original PNGs from `assets/static/paper/` in the [Car Coop server](https://github.com/haukepauke/car-coop). The color, typography and layout reference is `assets/styles/paper.css`.

Android shows a circular crop of the scene. Flutter expands it to the full illustration once the image loads. Keep Android disabled in `flutter_native_splash` to preserve the custom themes. Regenerate the Android image and previews with `flutter test tool/render_launch.dart` when the artwork or layout changes.

The fonts in `fonts/` load from the app bundle. Fraunces and Open Sans use the web app’s Latin and extended Latin subsets. Each WOFF2 was saved as a standalone TTF with fontTools by setting `TTFont.flavor` to `None` before saving. Keep the extended families in the fallback lists for Polish and other accented text. The control icons use Font Awesome Free 7.2.0 Solid from the web app’s Font Awesome package. Keep the OFL notices with the fonts.

The Android launcher uses the side-view tuk-tuk in [the icon proposal](../docs/android-icon-proposal.svg). The adaptive layers and legacy PNGs live in `android/app/src/main/res`. Keep the foreground centered inside the 66 dp safe circle on the 108 dp canvas. The monochrome vector supplies the silhouette for themed icons. The older `docs/tuktuk-icon/preview.cjs` script renders the previous artwork.

These commands regenerate the iOS icon and splash assets only.

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
