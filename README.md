# television-ssh-flake

## Installation

### flakes + home-manager

Ajouter notre dépôt en inputs:
```
television-ssh.url = "github:gfriloux/television-ssh-flake";
```

Ensuite dans votre config `home-manager`:
```
modules = [
  television-ssh.homeModules.default
];

programs.television-ssh.enable = true;
```

### À la main

Installer les dépendances:

- [tv](https://github.com/alexpasmantier/television)
- `ssh`
- `awk`
- `bat`
- `grep`

Copier `ssh.toml` dans `~/.config/television/cable/`.

## Utilisation

Invoquer `tv ssh` va permettre de lister vos configs
`ssh` via [tv](https://github.com/alexpasmantier/television) afin
de vous connecter aux machines déclarées.

Pour cela, vos configs doivent être dans `~/.ssh/config.d`.

> **Limitation connue** : `source.command` liste uniquement les blocs `Host`
> physiquement présents sous `~/.ssh/` (`config` et `config.d/*`). Les
> directives `Include` de `ssh_config(5)` pointant en dehors de `~/.ssh`
> (ex. `/etc/ssh/ssh_config.d/*.conf`) ne sont pas suivies : les hôtes
> qu'elles déclarent sont connectables via `ssh <host>` mais n'apparaissent
> pas dans le channel `tv ssh`. Voir issue #12.

### Ajouter des scripts

Par exemple, si vos configs sont dans `vaultwarden`, vous
pouvez créér `~/.ssh/scripts/update`:
```bash
#!/usr/bin/env bash

rbw ls                                         \
  | grep '.ssh.conf'                           \
  | xargs -t -I {} sh -c "rbw get {} >~/.ssh/config.d/{}"

find ~/.ssh/config.d/ -maxdepth 1 -mmin +10 -type f -exec rm {} \;

exit 0
```

cela vous permettra d'invoquer la récupération de vos
configs `ssh` via `ctrl+u` depuis `tv ssh`.

## Tests

```
nix flake check
```

Cette commande lance trois vérifications, définies dans `tests/default.nix` :

- `shellcheck` sur les commandes `source`, `preview` et `connect` de `ssh.toml` ;
- la commande `source` exécutée sur le faux `~/.ssh` de `tests/fixtures/home`,
  dont la sortie doit être égale à `tests/fixtures/expected-hosts` ;
- la commande `preview` exécutée sur le même faux `~/.ssh` pour l'hôte `work`,
  dont la sortie (sans les couleurs de `bat`) doit être égale à
  `tests/fixtures/expected-preview-work`.

Pour ajouter un cas : compléter `tests/fixtures/home/.ssh/` et
`tests/fixtures/expected-hosts` (une entrée par ligne, triées). Si le nouveau
cas contient le mot `work`, mettre aussi à jour
`tests/fixtures/expected-preview-work`.
