# 🛠️ Module 3: Design Challenges in Silicon

You have the theory. You know how to count. Now, you are going to become **Hardware Architects**. Using the simulator tool **Digital**, your mission is to build the "Brains" for four different systems using only the **Logic Primitives** we’ve discussed.

Remember: Don't think about "math." Think about the **Yes/No Question** each system needs to ask.

---

## 💻 The Tool: Digital
Open the **Digital** simulator on your laptop. This is your "Virtual Silicon" workbench. You will drag and drop gates, wire them together, and test if your logic survives.



---

## 🛰️ Mission 1: The Secure Vault (Unanimity)
**The Scenario:** You are designing the entry system for a high-security server room. 
* **The Question:** "Are BOTH the physical key and the biometric scan present?"
* **Input A:** Physical Key (1 = Present)
* **Input B:** Biometric Scan (1 = Present)
* **The Goal:** The door (Output) only opens if **both** are True.

**Task:** Identify the correct gate and wire it up.

---

## 🚨 Mission 2: The Perimeter Alarm (Response)
**The Scenario:** You are protecting a house with two sensors.
* **The Question:** "Has the window been broken OR has the front door been opened?"
* **Input A:** Window Sensor (1 = Broken)
* **Input B:** Door Sensor (1 = Open)
* **The Goal:** The Siren (Output) must go off if **at least one** sensor is triggered.

**Task:** Implement the logic that ensures the fastest response to any threat.

---

## 🎭 Mission 3: The "Identity Mirror" (Mismatch)
**The Scenario:** You are building a system that detects when someone is trying to impersonate a user.
* **The Question:** "Is the current input different from the saved ID bit?"
* **Input A:** Stored ID (1 or 0)
* **Input B:** User Input (1 or 0)
* **The Goal:** The Alert (Output) should trigger **only if there is a disagreement**. If they are both 0 or both 1, the alert stays silent.

**Task:** Use the gate of "Conflict" to detect this mismatch.



---

## 🏆 The Grand Challenge: The Majority Vote
**The Scenario:** You have a panel of 3 Judges.
* **The Question:** "Do at least 2 out of the 3 judges agree on 'Yes'?"
* **Inputs:** Judge A, Judge B, Judge C.
* **The Goal:** The decision (Output) is 'Yes' only if **the majority** says so.

**Architect's Hint:** This isn't just one gate. You need to combine them. Think: 
*(Judge A and B agree)* **OR** *(Judge B and C agree)* **OR** *(Judge A and C agree)*.



---

## 🛠 Why This Matters for the Hardware Bottleneck
In a real CPU, these small "blocks" of logic are repeated millions of times. When you combined gates for the **Majority Vote**, you just built a "Combinational Circuit." 

The "Bottleneck" in hardware happens when these circuits get so large that the signal takes too long to travel from the first gate to the last. As an architect, your job is to ask the question using the **fewest gates possible** to keep the system fast.

---

> **Architect's Insight:**
> You just built four different "computers" without writing a single line of code. You are now speaking the native language of the transistor.