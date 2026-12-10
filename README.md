# NixOS dotfiles

These are the settings for my NixOS desktop.

## Where things live

- [`machines/`](modules/machines/) has the settings and hardware configuration for each computer.
- [`profiles/`](modules/profiles/) groups settings that machines can share.
- [`features/`](modules/features/) holds the individual pieces, like audio and terminal settings.
- [`users/`](modules/users/) has my account settings and dotfiles.

Start with [`machines/desktop/`](modules/machines/desktop/) to see how my desktop is put together.
