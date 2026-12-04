# Zero Engine

<p align="center">
  <img src="assets/zero-engine-overview.svg" alt="Zero Engine project overview" width="100%">
</p>

[![Latest release](https://img.shields.io/github/v/release/Default-26/zero-engine?display_name=tag)](https://github.com/Default-26/zero-engine/releases/latest)
![Godot 4.7.2-stable](https://img.shields.io/badge/Godot-4.7.2--stable-478cbf?logo=godotengine&logoColor=white)
![Windows x86_64](https://img.shields.io/badge/platform-Windows_x86__64-0078D6?logo=windows&logoColor=white)

Zero Engine is a community fork of [Godot Engine](https://github.com/godotengine/godot),
based on `4.7.2-stable`. It brings Unity-inspired editor defaults to Godot
while keeping the engine open source.

## Download

Get the latest Windows x86_64 editor and the sample Hub project from
[**GitHub Releases**](https://github.com/Default-26/zero-engine/releases/latest).

Each release archive includes:

- The Windows x86_64 Godot editor.
- `hub/`, a separate Godot project for locating and launching the editor.
- A copy of this README.

### Quick start

1. Download and extract `godot-unity-build.zip`.
2. Launch `godot.windows.editor.x86_64.exe` to open the editor.
3. To try the Hub project, open `hub/project.godot` with the editor.

## What's customized

- Unity-inspired default editor theme and dock layout.
- A centered Play toolbar.
- A Windows editor build workflow in GitHub Actions.

The source changes are in `editor/editor_node.cpp` and
`editor/settings/editor_settings.cpp`. The original patch is kept at
[`patches/unity-like.patch`](patches/unity-like.patch).

## Repository layout

- `editor/`, `core/`, `scene/`, `servers/`, and other top-level folders: Godot engine source.
- `hub/`: the separate launcher project.
- `patches/`: the original customization patch.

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
- License: [MIT](LICENSE.txt)

Godot Engine is developed by the Godot contributors. This repository is an
independent community customization and is not affiliated with or endorsed by
the Godot Foundation.
