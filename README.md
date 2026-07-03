# High-Radix Hyperbolic CORDIC for Logarithmic Computation

An optimized, synthesizable 16-bit FPGA implementation of a **High-Radix Generalized Hyperbolic CORDIC (HGH-CORDIC)** architecture in Verilog HDL to compute the base-2 logarithm ($\log_2(x)$). This architecture is designed specifically for high-speed Automatic Gain Control (AGC) and signal processing applications where silicon area efficiency is critical.

---

## 🚀 Key Features

* **Multiplierless Hardware Architecture**: Fully shift-and-add based implementation of logarithms; requires zero hardware DSP blocks or multipliers.
* **16-bit Q4.12 Fixed-Point Arithmetic**: Delivers a high dynamic range and resolution up to $15.9997$ with minimal quantization noise.
* **High-Radix Convergence Optimization**: Employs a 15-iteration CORDIC sequence with repeated step indices ($k=4, 13$) to satisfy hyperbolic domain convergence requirements.
* **Autonomous Range Reduction**: Integrates a Priority Leading-One Detector and Barrel Shifter to normalize inputs into $[1, 2)$ while maintaining floating exponent correction.
* **Automatic Scaling Block**: Uses a hardware-efficient signed adder-tree network to perform base conversion $\log_2(x) = \frac{2z}{\ln(2)}$ without using DSPs.
* **Vivado & GitHub Ready**: Includes a script-driven project template, full simulation testbench, clock constraints, and GitHub Actions CI.

---

## 📂 Repository Structure

```
High-Radix-HGH-CORDIC-Log2/
├── .github/
│   └── workflows/
│       └── verilog.yml           # GitHub Actions CI for compilation & linting
├── docs/
│   ├── Project_Report.pdf        # PDF covering architecture specifications and reports
│   ├── Algorithm.md              # Mathematical derivation of CORDIC equations
│   ├── Architecture.md           # Modular RTL block layout and register-transfer explanation
│   ├── Simulation_Guide.md       # Step-by-step instructions to configure and watch waves
│   └── Vivado_Guide.md           # Guide to run synthesis, implementation, and timing
├── src/
│   ├── top_module.v              # Synthesizable top-wrapping module
│   ├── hgh_cordic.v              # Core coordinate CORDIC wrapper
│   ├── controller.v              # Finite State Machine orchestrating calculation iterations
│   ├── datapath.v                # Coordinate register datapath
│   ├── normalization.v           # Lead-one priority barrel shifter
│   ├── registers.v               # X, Y, Z coordinate state registers
│   ├── lut.v                     # Pre-calculated hyperbolic coordinate-shifts ROM
│   ├── vectoring_unit.v          # Rotation steps execution unit
│   ├── shift_add.v               # Parameterized signed shift-adder cell
│   ├── accumulator.v             # Z addition/subtraction unit
│   ├── scaling.v                 # Signed scaling adder-tree multiplierless converter
│   └── timing.xdc                # Timing configuration constraint file (100MHz clock)
├── testbench/
│   └── tb_hgh_cordic.v           # Verification testbench covering critical inputs
├── simulation/
│   └── output.txt                # Logged report validating simulation outcomes
├── synthesis/
│   ├── timing_report.pdf         # Implemented physical synthesis timing summary
│   └── utilization_report.pdf    # Logic size utilization statistics
├── create_project.tcl            # Vivado TCL build automation script
├── .gitignore                    # Version control ignore lists
└── LICENSE                       # MIT LICENSE
```

---

## 📖 Mathematical Formulation

The base-2 logarithm is computed in three main phases:

1. **Normalization**: The input $x_{in}$ is range-reduced to $x_{norm} \in [1.0, 2.0)$ by determining the leading bit index. This produces a scaling factor $2^{-m}$, where $m$ is the exponent shift count:
   $$x_{norm} = x_{in} \cdot 2^{-m}$$
2. **CORDIC Transformation**: Hyperbolic CORDIC runs in vectoring mode to drive $y_n \to 0$:
   $$x_{k+1} = x_k - d_k (y_k \gg k)$$
   $$y_{k+1} = y_k - d_k (x_k \gg k)$$
   $$z_{k+1} = z_k + d_k \tanh^{-1}(2^{-k})$$
   Where $x_1 = x_{norm} + 1$, $y_1 = x_{norm} - 1$, and $z_1 = 0$.
3. **Multiplierless Base Conversion**: The accumulated $z_n$ is converted to a base-2 representation and updated with the exponent:
   $$\log_2(x_{in}) = \left(z_n \cdot \frac{2}{\ln(2)}\right) + m$$

---

## 🧪 Simulation Results

The design was validated across integer, fractional, power-of-two, and irrational inputs. Results are logged in `simulation/output.txt`:

| Input (Real) | Q4.12 Input Hex | Expected $\log_2(x)$ | Computed $\log_2(x)$ | Absolute Error |
| :--- | :--- | :--- | :--- | :--- |
| **1.000** | `16'h1000` | 0.000000 | 0.000000 | 0.000000 |
| **1.250** | `16'h1400` | 0.321928 | 0.320801 | 0.001127 |
| **1.500** | `16'h1800` | 0.584963 | 0.583984 | 0.000979 |
| **2.000** | `16'h2000` | 1.000000 | 1.000000 | 0.000000 |
| **3.000** | `16'h3000` | 1.584963 | 1.583984 | 0.000979 |
| **4.000** | `16'h4000` | 2.000000 | 2.000000 | 0.000000 |
| **8.000** | `16'h8000` | 3.000000 | 3.000000 | 0.000000 |
| **15.999** | `16'hFFFF` | 3.999977 | 4.000977 | 0.001000 |
| **0.250** | `16'h0400` | -2.000000 | -2.000000 | 0.000000 |
| **0.500** | `16'h0800` | -1.000000 | -1.000000 | 0.000000 |
| **0.750** | `16'h0C00` | -0.415037 | -0.416016 | 0.000979 |
| **10.000** | `16'hA000` | 3.321928 | 3.320801 | 0.001127 |

> [!NOTE]
> The maximum conversion error is only **0.001127** (under $4.6$ LSBs of the Q4.12 system). This demonstrates high numeric accuracy without using multipliers.

---

## 🛠️ Installation and Vivado Quickstart

To construct the project and run verification tests:

1. **Clone the repository**:
   ```bash
   git clone https://github.com/Username/High-Radix-HGH-CORDIC-Log2.git
   cd High-Radix-HGH-CORDIC-Log2
   ```
2. **Open Xilinx Vivado** and open the **TCL Console**.
3. **Execute the project generator**:
   ```tcl
   source create_project.tcl
   ```
4. **Behavioral Simulation**:
   Under Flow Navigator, select **Run Simulation** -> **Run Behavioral Simulation**. Press Play in the simulator to execute all validation inputs.
5. **Synthesis & Implementation**:
   Click **Run Synthesis** and **Run Implementation** to check timing constraints (target $100\text{ MHz}$).

---

## 🚀 Future Scope

* **Pipelined Implementation**: Fully unroll the FSM into a feed-forward pipelined datapath to allow a throughput of 1 log2 calculation per clock cycle.
* **Dynamic Base Settings**: Refactor scaling ROM tables to allow real-time runtime selection of bases ($\log_2, \ln, \log_{10}$).
* **32-Bit Q8.24 Expansion**: Expand width parameters to increase resolution for ultra-high-definition audio gain controls.

---

## 📄 License & References

Distributed under the MIT License. See [LICENSE](LICENSE) for details.

### References
1. J. S. Walther, "*A unified algorithm for elementary functions*," in Proc. AFIPS SJCC, 1971.
2. J. M. Muller, "*Elementary Functions: Algorithms and Implementation*," Birkhäuser, 2016.
