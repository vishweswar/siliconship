# 🕹️ Project: The Digital Organism

You have built the logic primitives, the math engines, and the switches. Now, we combine them into a single **Processing Element (PE)**. Your task is to design the "Brain" for a single cell in a 64-node society.

This cell must listen to its **8 neighbors** and decide whether to be ON or OFF in the next moment based on two different "Silicon Constitutions."

---

## 🏗️ Step 1: The Neighborhood Sum (The Adder Tree)
Before your cell can make a decision, it needs to know how many of its neighbors are active. 
* **The Inputs:** 8 wires (one from each neighbor). Each is a 1 (Yes) or a 0 (No).
* **The Task:** Build an **Adder Tree** to sum these 8 bits into a single binary number (0 to 8).



---

## 🏛️ Step 2: Implementing the Constitutions
Now that you have the **Sum**, you must implement the logic for the two competing "Silicon Nations."

### ⚡ The Darwinian Rule (Selection)
This rule is about strict, competitive survival. 
* **The Question:** "Is my neighbor count **exactly** 2 OR 3?"
* **The Hardware:** You need to build two **Comparators** (one checking if the sum equals 2, one for 3) and an **OR** gate to combine the result.

### 🌀 The Kanian Rule (Resonance)
This rule is about universal balance and oscillation.
* **The Question:** "Is my neighbor count an **ODD** number?"
* **The Hardware:** This is the ultimate "Architect's Shortcut." You only need to look at the **LSB (Least Significant Bit)** of your binary sum. If that bit is a '1', the number is Odd. If it's '0', it's Even.



---

## 🚦 Step 3: The Policy Switch (The MUX)
To make your hardware **Heterogeneous** (able to run different types of logic), you will use a **Multiplexer (MUX)** to choose which rule governs your cell at any given time.

* **Input 0:** The result of the Darwinian Logic.
* **Input 1:** The result of the Kanian Logic.
* **Select Line:** The "Global Philosophy" switch.

---

## 🏃 Digital Lab Activity: Building the "Cell Brain"
Open **Digital** and attempt to wire this "System-on-a-Cell":

1. **Pins:** Create 8 Input Pins representing your neighbors.
2. **Sum:** Use Adders to create a 4-bit output representing the total count.
3. **Logic:** Build the "Exactly 2 or 3" circuit and the "Odd/Even" circuit.
4. **MUX:** Wire both results into a MUX so you can switch between them instantly.



---

## 🛠️ Why This Matters for the Hardware Bottleneck
In the next phase, we will run this logic on an **8x8 grid**. 
* In **Software**, a computer asks these questions one by one (Sequentially). It has to loop through 64 pixels, which takes time.
* In **Hardware**, all 64 "Cell Brains" ask their questions and update **at the exact same time** (Parallel).

The "Hardware Bottleneck" is the reason we are here. Software is forced to wait; hardware is designed to act. By building the logic for one cell, you have designed the architecture for a massively parallel processor.

---

> **Architect's Insight:**
> You have successfully designed the **Control Logic** for a digital organism. You are no longer just a student; you are a **Silicon Architect**.