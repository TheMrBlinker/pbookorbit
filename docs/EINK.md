# The e-ink screen

Every frame on e-ink is a slow screen update, so nothing should draw while the app is
idle. Anything that animates (a blinking cursor, `BusyIndicator`, transitions, Flickable
momentum) keeps the display busy and makes the whole device feel frozen. The diagnostics
log counts frames, which should be 0 when idle.

Updates that overlap queue: each waits until the panel has finished the one before, about
450 ms with the standard waveform. The app works around this in three places:

- **Scrolling.** A list switches to A2, the fast black-and-white mode, while it scrolls,
  and back once it stops (`A2Scrolling.qml`, `Eink::enterA2ForFlick()`).
- **Pressed looks.** A button's pressed look is drawn first and what the tap opens covers
  it, so every pressed look (buttons, menu rows, tappable info fields; see
  `PressArea.qml`) draws with the fast black-and-white waveform, about 240 ms
  (`Eink::requireFastUpdate()`). Taps that change nothing on screen, such as a book
  row's, don't ask for it, or the next screen and its covers would draw in black and
  white. It asks the platform plugin for `DynamicBW`, not `PartialBW`: the plugin keeps
  the highest-ranked type asked for since its last update, and `PartialBW` ranks below the
  default.
- **The keyboard.** The plugin's own update of the keyboard's area after it closes is
  turned off (`Eink::reduceKeyboardUpdates()`). The app redraws the whole window then
  anyway, and the extra update made everything after it wait about 0.4 s. The keyboard's
  word suggestions are hidden (`KBD_HIDE_SUGGESTIONS`): inkview redrew the whole keyboard
  after each key and waited for each suggestion's update, adding about 50 ms before the
  letter appeared. The keyboard draws its keys itself, with the standard waveform; no
  keyboard flag or plugin call changes that.
