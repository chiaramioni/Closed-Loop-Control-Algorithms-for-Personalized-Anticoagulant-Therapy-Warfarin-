# Closed-Loop Control Algorithms for Personalized Anticoagulant Therapy (Warfarin)

Design, tuning, and *in-silico* validation of discrete-time closed-loop control algorithms in **MATLAB & Simulink** to automate Warfarin dosing and regulate blood coagulation (**INR**) within the safe therapeutic window.

---

## 🎯 Clinical & Control Objectives

Warfarin is a widely used anticoagulant whose dosing is challenging due to high inter- and intra-patient variability (diet, concomitant drugs, comorbidities). The goal of this project is to maintain the patient's **International Normalized Ratio (INR)** at the target reference value of **2.5** while avoiding both thrombotic risks (`INR < 2.0`) and bleeding risks (`INR > 3.0`).

Specifically, all control strategies are designed and tuned to satisfy:
* **Therapeutic Safety Window:** `2.0 ≤ INR(t) ≤ 3.0` within 5 days from the reference step change (`t ≥ 168 h`).
* **Asymptotic Reference Tracking:** `INR(t) → 2.5` as `t → ∞` (zero steady-state error).
* **Actuation Constraints:** Non-negative and bounded oral Warfarin dosage (`0 ≤ u(k) ≤ 50 mg`).

---

## 📂 Repository Structure

The codebase is organized by project tasks, with each folder containing its standalone simulation entry point (`main_task_XX.m`) and Simulink models:

* **`Task 1 — Discrete-Time PID Control`**
  * Custom discrete-time PID controller implemented via interpreted MATLAB functions in Simulink.
  * Tuned on a nominal subject (`patient#001`) and validated across the entire virtual cohort (`100` non-linear PK/PD patients).
* **`Task 2 — Linearized System Modeling & Validation`**
  * Discrete-time first-order linear model describing log-transformed INR dynamics (`y(k) = ln(INR(k))`, with `a = 0.84`, `b = 0.05 mg⁻¹`).
  * Open-loop step response comparison against the full non-linear Pharmacokinetic/Pharmacodynamic (PK/PD) patient simulator.
* **`Task 3 — Model Predictive Control (MPC)`**
  * Custom MPC formulation built on the linearized state-space model (`x(k) = ln(INR(k))`) with input saturation constraints (`0 ≤ u(k) ≤ 50 mg`).
  * Evaluated on both the linearized plant and the non-linear PK/PD population, analyzing steady-state offset caused by plant-model mismatch.
* **`Task 4 — Offset-Free MPC with Integral Action`**
  * Extended MPC formulated in **full-increment velocity form** to introduce integral action and eliminate steady-state tracking errors across heterogeneous patients.
  * Benchmarked both in unconstrained mode and with physical dosage constraints (`u(k) ≥ 0 mg`).

---

## 🛠️ Technical Implementation & Validation

* **Environment:** MATLAB & Simulink (R2023b compatible).
* **Custom Control Architecture:** All PID and MPC algorithms are implemented from scratch in discrete time using **interpreted MATLAB functions** inside Simulink (without relying on built-in Simulink PID/MPC library blocks).
* **In-Silico Population Trial:** Performance and robustness are assessed across 100 virtual patients using **spaghetti plots** (individual INR and dosage trajectories) and **mean ± 1 SD envelopes**.

---

## 🚀 How to Run

1. Open MATLAB and navigate to the desired task folder (e.g., `Task_1`, `Task_3`, or `Task_4`).
2. Run the corresponding main script (`main_task_XX.m`) to automatically load simulation parameters, execute the Simulink model, and generate the single-patient and population-level plots.
> **Note on Proprietary Course Material:** To respect university copyright,  the virtual patient dataset `patient#001.mat`–`patient#100.mat`) provided by the course instructors are excluded from this public repository. 
