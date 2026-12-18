# Text size and accessibility

The app follows the system's text settings (Settings > Accessibility > Text & contrast) as
the firmware's own Qt apps do. `Accessibility` (`accessibility` in QML) reads them with the
SDK's `inkview/accessibility_text.h`, the same calls the firmware's Qt controls make:

- **Text size**, a percentage from 100 to 200, in steps as small as 1
- **Bold text**
- **Grey text contrast**
- **The font** (`iv_get_default_font()`), OpenDyslexic when chosen. With OpenDyslexic,
  inkview reports the size as 100, so its text isn't enlarged, in the system apps either.

A change reaches the running app as `EVT_CONFIGCHANGED`, and it reads them again. They're
stored in `system/config/global.cfg`, which the emulator reads too, so they can be tried
there: `textScale=150`, `boldTextEnabled=1`, `highContrastEnabled=1`,
`openDyslexicEnabled=1`.

Text is `StyledText`: a size from the type scale in `units.js` (the firmware's, from its
`FontStyles`), multiplied by the text size, in the system font, bold when bold text is on,
with lines closing up slightly as it grows. Grey text goes through `Units.grey()`, which
gives black when contrast is on; grey lines stay grey.

Layout follows the system apps at large sizes:

- List rows, info cells and wrapping text grow with the text (`Units.textScale()`).
- Toolbars, the sub-toolbar, buttons and menu rows keep their height and cut their text
  short. A toolbar's title fades out at its right end instead (`HeaderTitle.qml`), as in
  the firmware's Qt apps. Menus widen to fit, up to the window's width.
- Icons, covers, section boxes and the jump rail's letters keep their size.
