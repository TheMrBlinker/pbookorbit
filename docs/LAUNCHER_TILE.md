# Home screen tile and task manager

On every start the app checks it has a PBookOrbit tile, with its own icon, on the
applications screen. The code is in `src/ui/launchertile.cpp`. NOTES.md covers the
`view.json` format and how the task manager picks names and icons.

- **Icons.** They're built into the app from the SVGs in `src/icons` (`make icons`), and
  written to `applications/icons/pbookorbit.bmp` and `pbookorbit_f.bmp` (focused) if
  they're missing. Replace them there to change the tile, or delete them to get the
  defaults back on the next start. On the Era Color they must be 110x110, 8-bit grey, or
  the tile won't line up.
- **The tile.** The app adds itself to the launcher's `system/config/desktop/view.json` as
  `U_pbookorbit`, at the end of the first group, after saving the original as
  `view.json.before-pbookorbit`. It only places the tile once, so moving or removing it on
  the device sticks.
- **Restart.** The launcher only reads `view.json` at boot, so the tile appears after a
  restart. The first time, the app explains this and offers to restart.
- **Task manager.** The running task is given the same name and icon, so the task manager
  shows PBookOrbit instead of `pbookorbit`.
