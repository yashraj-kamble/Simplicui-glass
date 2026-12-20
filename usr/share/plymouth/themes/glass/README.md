# Glass Plymouth theme

This script-plugin theme uses the Glass background, a translucent panel, and a
blue animated ring. Install the theme at `/usr/share/plymouth/themes/glass`,
set `Theme=glass` in `/etc/plymouth/plymouthd.conf`, and regenerate the
initramfs with `sudo plymouth-set-default-theme -R glass`. Plymouth is loaded
from the initramfs, so changing the theme without rebuilding it will not show
the new splash. Your mkinitcpio HOOKS must include `plymouth`.
