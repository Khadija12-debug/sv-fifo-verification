# SystemVerilog Object-Oriented Verification of a Synchronous FIFO

## 📌 Project Overview
This project demonstrates the application of Software Engineering principles to hardware verification. I designed a parameterized Synchronous FIFO (First-In, First-Out) memory buffer in SystemVerilog and built a self-checking, Object-Oriented (OOP) testbench to verify its functionality.

This project was built to bridge my software engineering background with digital design verification (DV) methodologies.

## 🏗️ Testbench Architecture
The verification environment mimics a modern software testing framework:
*   **Interface (`fifo_if`):** The bridge that allows software classes to drive physical hardware pins.
*   **Transaction Class:** A data object (`rand` variables) that generates constrained-random read/write commands.
*   **Driver Class:** Consumes transaction objects and translates them into pin-level toggles on the interface.
*   **Scoreboard Class:** A software reference model. It uses a SystemVerilog Queue to act as a "cheat sheet," automatically comparing the hardware's output against the expected data to catch errors.

## ⚙️ Tools Used
*   **Language:** SystemVerilog (IEEE 1800-2012)
*   **Simulator:** Synopsys VCS (via EDA Playground)
*   **Methodology:** Object-Oriented Programming (OOP), Constrained-Random Verification, Self-Checking Testbench.

## 🚀 How to Run 
You can run this simulation instantly in your browser without installing any tools.
👉 **[Click below to run the live simulation on EDA Playground] 
https://www.edaplayground.com/x/YmTz

## 📊 Results
The testbench successfully generates 20 random operations. The scoreboard automatically flags any mismatches. 
(See `simulation_log.txt` for the full output)

*Created by Khadija Javed 