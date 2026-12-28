# AI vs NPC

> **Status:** Archived Prototype (Development Discontinued)  
> **Engine:** Godot Engine 4 (GDScript)  
> **Language:** Turkish (UI, Subtitles & Voiceovers)

**AI vs NPC** is a 3D sci-fi first-person shooter (FPS) prototype developed in Godot 4. You play as a cybernetic operative who wakes up with memory loss inside an unknown sci-fi facility, battling corrupted robotic forces and a relentless psychological "brainwashing" signal while trying to uncover the truth behind the facility.

---

## Key Features & Mechanics

* **Dual-Mode Laser Weaponry:** Standard rapid laser fire (`Fire`) combined with a chargeable high-damage heavy laser beam (`alt_fire`).
* **Psychological "Brainwashing" System:** A dynamic mental corruption meter that increases over time and upon taking damage:
  * **> 25%:** Screen distortion, camera shake, and FOV fluctuations.
  * **>= 50%:** Inverted movement controls (`WASD`).
  * **>= 75%:** Inverted mouse look controls.
  * **100%:** Total neural takeover (Game Over).
* **Purification Capsules (`Arınma Kapsülü`):** Interactive sci-fi pods located in the facility that cleanse brainwashing levels and restore health.
* **Diverse Enemy AI (`NavigationAgent3D`):**
  * **Standard & Armored Units:** Patrol, pursue, and engage the player in close-to-mid range combat.
  * **Ranged Snipers:** Long-range threats guarding key facility chokepoints.
* **Multi-Phase Final Boss (`MBOSS`):** A massive mech boss featuring 4 distinct combat phases—switching from melee energy sword strikes to arm-mounted heavy laser cannons and summoning reinforcement waves as its health drops, complete with custom Turkish voice lines.
* **Progression & Exploration:** Keycard-locked security doors, interactive scanners, health drops, and scripted story dialogues.

---

## Controls

| Action | Key / Input |
| :--- | :--- |
| **Move** | `W`, `A`, `S`, `D` |
| **Sprint** | `Shift` |
| **Jump** | `Space` |
| **Primary Fire (Laser)** | `Left Mouse Button` (`Fire`) |
| **Charged Heavy Laser** | Hold & Release `Right Mouse Button` (`alt_fire`) |
| **Interact (Doors / Items)** | `E` (`interact`) |
| **Pause / Settings Menu** | `Esc` |
| **Developer God Mode** | `P` (Infinite Health, Max Damage & Speed) |

---

## Screenshots & Level Design

### Gameplay

| Main Menu | Sci-Fi Laboratory |
| :---: | :---: |
| ![Main Menu](screenshots/menu.png) | ![Laboratory](screenshots/lab.png) |

| Facility Combat | MBOSS Encounter (Phase 2) |
| :---: | :---: |
| ![Combat](screenshots/combat.png) | ![MBOSS Fight](screenshots/boss_phase2.png) |

### Behind the Scenes (Godot 4 Editor)

| Purification Capsule Setup | Facility Top-Down Layout |
| :---: | :---: |
| ![Capsule Editor](screenshots/capsule_editor.png) | ![Level Layout](screenshots/level_layout.png) |

---

## How to Run

1. Download or clone this repository.
2. Open **Godot Engine 4**.
3. Click **Import** and select the `project.godot` file inside the `Ai_vs_NPC` directory.
4. Press `F5` (or click **Run Project**) to launch the game.

---

*Note: This project is an early-stage prototype preserved for archival and portfolio purposes. All in-game menus, dialogues, and audio voiceovers are in Turkish.*
