# Downloads and existing books

## Downloads

Ebooks download to `/mnt/ext1/Books` and audiobooks to `/mnt/ext1/Audio Books`. After each
download the app asks the system to rescan, so the book appears in the system library.
Ebooks open in the system reader, and audiobooks in the Audiobooks app
(`/ebrmain/bin/audio_books.app`).

![A download from the dialog to the file, and what follows it](images/download.svg)

## Find books on this device

"Find books on this device", in the header menu, scans Books, Audio Books and Downloads for
files the app hasn't recorded, such as books downloaded with KOReader. It marks the ones in
the library as downloaded. A file matches a library book if, checked in order:

1. KOReader's BookOrbit plugin, if installed, lists it for this server in its state file
   (`bookorbit_sync_state*.lua` in `applications/koreader/settings`), and the file hasn't
   changed.
2. Its partial MD5 matches a library file's. This is KOReader's hash
   (`util.partialMD5`), which BookOrbit stores for every file.
3. Its file name matches a library file's.

For 2 and 3, the candidates are books in the same format whose title appears in the file
name.

A file that has candidates but matches none of them is kept as an unsure match, with the
best candidate. An example is an older copy of a book whose file BookOrbit has since
rewritten with new metadata, changing its hash and name. Unsure matches are only logged
for now: the dialog says how many books it matched, and unsure ones count as not matched
until there's a list to confirm them in (see TODO.md). See `src/core/bookfinder.h`.
