# Paper theme assets

The illustrations in `paper/` are the original PNGs from `assets/static/paper/` in the [Car Coop server](https://github.com/haukepauke/car-coop). The color, typography and layout reference is `assets/styles/paper.css`. The app uses the tuk-tuk for both launcher icons and splash screens.

The fonts in `fonts/` load from the app bundle. Fraunces and Open Sans use the web app’s Latin and extended Latin subsets. Each WOFF2 was saved as a standalone TTF with fontTools by setting `TTFont.flavor` to `None` before saving. Keep the extended families in the fallback lists for Polish and other accented text. The control icons use Font Awesome Free 7.2.0 Solid from the web app’s Font Awesome package. Keep the OFL notices with the fonts.

To regenerate the platform assets after replacing the tuk-tuk artwork, run these commands from the project root.

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
