# Zero Engine

<p align="center">
  <strong>A Unity-inspired Godot 4.7.2 editor build</strong>
</p>

Zero Engine is a customized build of [Godot Engine](https://github.com/godotengine/godot),
based on the `4.7.2-stable` source. It applies the Unity-like editor defaults
from this repository's patch while preserving Godot's open-source engine.

## Download

Get the latest Windows x86_64 editor and the sample Hub project from
[GitHub Releases](https://github.com/Default-26/zero-engine/releases/latest).

The release archive includes:

- The Windows x86_64 Godot editor.
- `hub/`, a separate Godot project for locating and launching the editor.
- The project README.

## What's customized

- Unity-inspired default editor theme and dock layout.
- A centered Play toolbar.

## Build from source

This project tracks Godot `4.7.2-stable` with the patch applied. Install the
Godot build dependencies and SCons, then run:

```sh
scons platform=windows use_mingw=yes arch=x86_64 target=editor \
  debug_symbols=no scu_build=yes d3d12=no
```

`d3d12=no` can be removed when the Direct3D 12 SDK dependencies are installed.
See the [Godot compiling guide](https://docs.godotengine.org/en/stable/engine_details/development/compiling/index.html)
for platform prerequisites.

## Upstream and license

- Upstream: [godotengine/godot](https://github.com/godotengine/godot)
- Base version: `4.7.2-stable`
- License: [MIT](LICENSE)

Godot Engine is developed by the Godot contributors. This repository is an
independent community customization and is not affiliated with or endorsed by
the Godot Foundation.
