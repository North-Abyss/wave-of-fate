
# 🌊 Wave of Fate  
*A 2D Metroidvania-style action platformer built with Godot 4.*  
Created for **Game Off 2025** – https://itch.io/jam/game-off-2025  

Check Out the Webpage : https://north-abyss.itch.io/wave-of-fate

Wave of Fate focuses on **tight character physics**, responsive controls, juicy combat feedback, and simple but reactive enemy AI. Inspired by classics like **Hollow Knight**, **Shovel Knight**, and modern Metroidvanias.

---

## 🎮 Key Features

### ⚔️ Combat & Pogo Mechanics
- **Directional Slashing**: Attack in 4 directions based on player input.
- **Pogo Jump Mechanics**: Downward slashes on enemies bounce the player upward, reset gravity stacking, and allow aerial combos/traversal.
- **Game Juice**:
  - Hit-stop pause on attack impact  
  - Camera shake  
  - Flashing + i-frame visual feedback  
- **Cinematics**:
  - Fade-in on spawn  
  - Fade-out on death  

---

## 🏃‍♂️ Advanced Movement & Physics

### 🧲 Stacking Gravity  
Custom gravity system that increases fall speed over time for a heavy, responsive jump feel.

### 🎯 Variable Jump Height  
Releasing the jump key early cuts vertical velocity, enabling precise platforming.

### 🕒 Coyote Time & Jump Buffering  
Jump inputs still register:
- **Coyote Time** → if pressed shortly after running off a ledge  
- **Input Buffer** → if pressed slightly before landing  

### 💥 Knockback System  
Taking damage applies:
- Directional knockback  
- Friction-based decay  
- Temporary i-frame immunity  

---

## 🧠 Enemy AI – Slime

### State Machine  
- **Patrol** – Bounces between walls  
- **Chase** – Aggroed when player enters detection range  

### Detection System  
- Area2D-based aggro sensor  
- Basic obstacle interaction  
- Applies damage + knockback to player  

---

## 🕹️ Controls
| Action | Input |
|--------|--------|
| Move | Arrow Keys  |
| Jump | S |
| Attack | X  |
| Pause | Esc |

---

## 🛠️ Installation & Setup

### 1. Download
Clone the repository:
```bash
git clone https://github.com/<your_username>/Wave-of-Fate.git
````

or download the ZIP and extract it.

### 2. Open in Godot

1. Launch **Godot Engine 4.x**
2. Click **Import**
3. Select the project’s `project.godot` file
4. Press **F5** to run

---

## 📂 Project Structure

```
/Player/
  Player.gd        # Movement, physics, state machine, combat, camera shake
/Enemies/
  Slime.gd         # Patrol + chase AI, gravity, wall collision
/Combat/
  Slash.gd         # Attack hitbox logic, pogo detection
```

---

## 📜 License

This project is **open source**.
You are free to use the code for your own learning or game projects.

---

## 🏆 Game Off 2025 Submission

This project is made for **GitHub Game Off 2025**.
Theme: TBD (based on official announcement).

---

## 🙌 Contributing

PRs, suggestions, and improvements are welcome!

---

## ⭐ Support

If you enjoy the project, please consider starring the GitHub repo!

---
