# k8sman для Linux arm64

Неофициальная сборка [matty234/k8sman](https://github.com/matty234/k8sman) под Linux arm64 (например, Asahi Linux на Apple Silicon). Upstream выпускает Linux только под x64.

- `upstream/` — сабмодуль на тег релиза upstream; свой код только в `.github/workflows` и `package.sh`.
- `build.yml` собирает на arm-раннере GitHub (`ubuntu-22.04-arm`) и выпускает релиз `v<версия>`: `k8sman-<версия>-linux-arm64.tar.gz` и `k8sman_<версия>_arm64.deb`.
- `update-upstream.yml` раз в день переводит сабмодуль на новый релиз upstream и запускает сборку.

## Установка

```sh
tar -xzf k8sman-*-linux-arm64.tar.gz -C ~/.local/opt   # или куда угодно
~/.local/opt/k8sman/install.sh                         # ярлык в меню и ~/.local/bin/k8sman
```
