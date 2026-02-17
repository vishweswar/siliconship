# 🌀 Project: Silicon-Kinship
**Massively Parallel Logic Workshop | By: Vishweswar Eswaran && Ananya Sharma**

Welcome to the **Silicon-Kinship** repository. This is not just a collection of files; it is a laboratory for exploring the **Hardware Bottleneck** and the power of emergent complexity.

---

## 🚀 Mission Start: The "Fork" Move
To participate in today's workshop and submit your final architecture, you must own a copy of this fabric.

1.  **Sign In:** Ensure you are logged into your GitHub account.
2.  **Fork:** Click the **'Fork'** button in the top-right corner of this page to create your own personal copy of the repository.
3.  **Clone:** Open your terminal and run the following to pull the fabric to your machine:
    ```bash
    git clone [https://github.com/vishweswar/siliconship.git](https://github.com/vishweswar/siliconship.git)
    cd siliconship
    ```

---

## 📚 Workshop Syllabus: The Fabric Hierarchy
The workshop is organized into three distinct layers of abstraction, moving from the "Atoms" of logic to the "Universe" of silicon.

### ⚛️ 1. Atoms (The Logic Primitives)
In this folder, we break down the **Physics of Yes or No**.
* **[A0] Binary Questions:** Aristotle and the foundation of choice.
* **[A1] Binary Counting:** Scaling "Yes/No" into numbers.
* **[A2] Binary Addition:** The logic of the Carry bit. 
* **[A3] Gate Design:** Turning human questions into silicon tools.
* **[A4] Memory Design:** Feedback loops and the birth of persistence. 
* **[A5] Choice (MUX):** Building hardware `if/else` statements. 

### 🧬 2. Molecules (The Living System)
Here, we combine our atoms to build a functional digital organism.
* **Game of Life:** Instructions for building your own **Processing Element (PE)**. 
* **`gol.c` / `gol.v`:** The software and hardware templates for the 8x8 grid. 

### 🌌 3. Universe (The Frontier)
The final transition from simulation to the real world.
* **FPGAs:** The roadmap to hardware design and professional resources. 

---

## 🛠️ The Architect's Toolkit
During this workshop, we will be using:
* **Digital:** A high-performance logic simulator.
* **GCC:** To compile the 8x8 logic fabric.
* **GitHub:** To version-control and "push" your final silicon designs.

---

## 🏆 Final Submission
Once you have completed your custom **Processing Element (PE)** circuit in the `molecules` folder:
1.  **Save Your Circuit:** Save your `.dig` file from the *Digital* simulator.
2.  **Commit Your Changes:**
    ```bash
    git add .
    git commit -m "Deploy: My Custom PE Core"
    ```
3.  **Push to Your Fork:**
    ```bash
    git push origin main
    ```

---

> **A tiny/not so tiny  note!**
> "The complexity isn't in the pixel; it's in the question you ask it. Hardware is not a wall; it's a fabric you weave."

**Ready to begin? Start with `atoms/A0/binary_questions.md`.**