# 🧱 Atari Breakout - x86 Assembly Edition

> **Created by:** Abeer & Wania  
> **Course:** Computer Organization & Assembly Language (COAL)  
> **Tech:** 16-bit 8086 Assembly (NASM)

A retro clone of the classic arcade game, built entirely from scratch using low-level Assembly language. No game engines, no libraries—just pure registers and interrupts.

---

## 📺 Gameplay Demo

https://github.com/user-attachments/assets/619c6695-6360-47bc-8fde-27a263af38f3


---

## 🕹️ Controls

| Key | Action |
| :--- | :--- |
| **⬅️ Left Arrow** | Move Paddle Left |
| **➡️ Right Arrow** | Move Paddle Right |
| **Spacebar** | Reset / Pause |
| **S** | Slow Down Time (Matrix Mode) |
| **F** | Speed Up |
| **⬇️ Down Arrow** | **God Mode:** Fastest Ball Speed |

## 🚀 Features

* **VGA Graphics:** Uses Mode 13h (320x200, 256 colors) for that authentic DOS look.
* **Physics Engine:** Custom logic for ball deflection, wall bouncing, and paddle angles.
* **Scoring System:** Tracks score and displays remaining lives dynamically.
* **Sound Effects:** Direct hardware manipulation of the PC Speaker (Ports 61h, 42h, 43h) for beeps and boops.
* **Difficulty Scaling:** Speed increases as you play, plus manual cheat codes.

## 🛠️ How to Run

You will need **DOSBox** and **NASM** to run this on a modern machine.

1.  **Clone the Repo:**
    ```bash
    git clone [https://github.com/yourusername/x86-Assembly-Breakout.git](https://github.com/yourusername/x86-Assembly-Breakout.git)
    ```
2.  **Open DOSBox** and mount your folder:
    ```bash
    mount c c:\path\to\your\folder
    c:
    ```
3.  **Assemble and Run:**
    ```bash
    nasm game.asm -o game.com
    game.com
    ```
---
## 🧠 Technical Highlights

* **Video Memory:** Direct pixel plotting using `INT 10h`.
* **Input Handling:** BIOS Interrupt `INT 16h` for keyboard input scanning.
* **Timing:** Custom delay loops to manage frame rate independent of CPU speed.
