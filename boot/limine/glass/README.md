# Glass for Limine

Matching wallpaper and Limine 12 settings. Copy `glass.png` to
`/boot/limine/glass/glass.png`, then merge `glass.conf` into the
global options at the top of your existing `/boot/limine.conf`. Keep all your
existing boot entries and their ordering.

If Secure Boot is enabled with an enrolled Limine config hash, append the
wallpaper's BLAKE2b hash to its path as `#<hash>`. For example, calculate it
with `b2sum /boot/limine/glass/glass.png` and use the 128-digit hash
after `#` on the wallpaper line. Without an enrolled hash, leave the path as
shown.

The Limine interface uses a dark blue glass-like backdrop and matching blue
accents. Limine does not blur the wallpaper; its terminal panel uses a
translucent background instead.
