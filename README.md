# Deckbuilder

Original mobile roguelike deckbuilder with poker-style scoring and synergy-driven modifier cards. Built in **Godot 4.x / GDScript**, data-driven, offline-first. Inspired by the genre, not by any specific game's expression: all names, art, designs, and formulas are original.

## Stack

- Engine: Godot 4.x (MIT license)
- Language: GDScript
- CI: GitHub Actions (unit tests + Android APK/AAB export)
- Save: local JSON, no backend

## Repo layout

    /src/core      scoring engine, seeded RNG, run state (pure logic, unit-tested)
    /src/cards     card + deck definitions and logic
    /src/jokers    modifier ("Joker") system and hooks
    /src/ui        screens, HUD, shop
    /src/scenes    Godot scenes
    /src/data      JSON data: cards, modifiers, balance
    /assets        original art, fonts, sfx (see assets/LICENSES.md)
    /tests         unit tests for scoring and balance
    /build         export presets and CI scripts

## Getting started

1. Install Godot 4.x.
2. Open project.godot in Godot.
3. Run the main scene, or run tests with: godot --headless -s tests/run_tests.gd

## MVP scope

1. Run loop: blind -> play hand -> score -> shop -> next blind -> boss blind -> win/lose.
2. Standard 52-card deck + 3-5 hand types.
3. 10-15 modifier cards with clear synergies.
4. Scoring engine as pure functions, heavily unit-tested.
5. Shop + economy (money, rerolls, interest).
6. Local save/resume.
7. Placeholder art.

Cut for later: multiple decks, stakes, challenges, unlock meta, animation polish.

## CI

- test.yml: headless GDScript unit tests on every push/PR to main.
- android-build.yml: exports APK/AAB on tags, uploads to GitHub Releases.

## Contributing

See CONTRIBUTING.md. Branch protection on main: PRs require passing tests + build.
