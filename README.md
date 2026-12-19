# Zig Lunar Lander

An experimental Lunar Lander game and modular 2D game engine written in Zig using Raylib.

The project explores game engine architecture, manual memory management, rendering abstractions, physics simulation, state machines, procedural generation, and gameplay recording.

Rather than relying on an existing game engine, the project implements its own engine subsystems on top of Raylib.

## Game Features

- Lunar lander flight simulation
- Ship rotation, thrust, and gravity
- Procedural terrain generation
- Landing pads and landing evaluation
- Collision detection
- Scoring and gameplay rules
- Camera movement and zoom
- Gameplay recording and replay
- Animated menus and backgrounds
- Sound effects
- In-game debugging tools

## Engine Features

- Modular engine architecture
- Scene management with virtual function tables
- Render command queue
- Transformation system
- GUI rendering
- Resource management
- Audio rendering
- Input management
- Event processing
- Declarative state machines
- Basic physics and collision detection
- Tweening and animation
- Camera abstraction
- Procedural noise generation
- Debug visualization
- General-purpose, level, and frame allocators

## Architecture

The project is divided into four primary modules:

| Module | Responsibility |
|---|---|
| `engine` | Reusable game engine infrastructure |
| `game-core` | Gameplay objects, terrain, physics integration, rules, and replay |
| `game` | Game scenes, application lifecycle, and orchestration |
| `tools` | Independent development and debugging tools |

## Gameplay Replay

The replay system records gameplay frames using a bounded ring buffer, allowing older frames to be overwritten while preserving chronological playback order.

Recorded gameplay can be consumed by a dedicated replay scene.

## Developer Tools

The project includes a standalone game object viewer and in-game debugging interfaces for inspecting game objects, collision geometry, and engine behavior.

## Technology Stack

- Zig 0.15.2
- Raylib
- Raygui
- Zig Build System
- Zig Standard Library

## Building and Running

Run the game:

```sh
zig build run -- game
```

Launch the game object viewer:

```sh
zig build run -- objectview
```

Run tests:

```sh
zig build test
```

Run the custom test target:

```sh
zig build vtest
```

## Project Goals

- Explore Zig Lang

## Project Status

This is an experimental personal engineering project developed in 2026.

The engine is designed primarily for learning and experimentation rather than production use. Some subsystems, developer tools, and tests remain incomplete.
