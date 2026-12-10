# Deep Work

Block distracting websites + auto wifi cutoff at night.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/elitan/deepwork/main/install.sh | bash
```

Requires `~/bin` in PATH.

## Usage

```bash
dw              # start (wifi cuts at 20:30)
dw 21:00        # start with custom cutoff
dw select       # interactively pick sites to block
dw status       # show status
dw stop         # stop
```

## How it works

- Blocks sites via `/etc/hosts`
- Cuts wifi at cutoff time (default 20:30)
- Restores wifi at 06:30
- Checks every 5 min + on wake
