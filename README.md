DC–DC Buck Converter — Design and Simulation in MATLAB/Simulink
Modeling, steady-state verification, parameter sensitivity, dynamic response, and preliminary efficiency analysis of a 24 V to 12 V step-down converter.
Project Overview
This project investigates the design and behavior of a DC–DC buck converter using MATLAB/Simulink and Simscape Electrical. It combines theoretical calculations with time-domain simulations to assess output-voltage regulation, inductor-current ripple, component selection, and response to a load change.
The Simulink model is organized into three subsystems in a single file (`buck.slx`):
`Buck converter` — nominal operation and steady-state analysis.
`Buck dynamic` — transient response to a step change in load resistance.
`buck efficiency` — input/output power measurements for efficiency investigation.
> **Project status:** Steady-state, component-sensitivity, and load-step results have been analyzed. The efficiency/power-balance section is still under validation; no verified efficiency value is reported here.
Design Specifications
Parameter	Symbol	Value Input voltage	$V_{in}$	24 V Target output voltage	$V_{out}$	12 V Nominal output power	$P_{out}$	60 W Nominal load resistance	$R$	2.4 Ω Switching frequency	$f_s$	50 kHz Duty cycle	$D$	0.5 Inductance	$L$	120 µH Output capacitance	$C$	47 µF Simulation duration	$t_{sim}$	20 ms Conduction mode	—	Continuous Conduction Mode (CCM)
For an ideal buck converter operating in CCM:
$$V_{out} \approx D V_{in}$$

$$\Delta I_L \approx \frac{(V_{in}-V_{out})D}{Lf_s}$$

$$\Delta V_{out} \approx \frac{\Delta I_L}{8Cf_s}$$

These expressions are used as reference values for the simulation results. They neglect nonideal component effects and capacitor ESR.
Simulation Model
The model uses a DC voltage source, a controlled semiconductor switch, a freewheeling diode, an inductor, an output capacitor, and a resistive load. Voltage and current sensors provide signals for post-processing in MATLAB.
Main model: `Models/buck.slx`
The dynamic-response subsystem includes an additional switched load branch. At 10 ms, the equivalent load resistance changes from approximately 4.8 Ω to 2.4 Ω, representing a load increase.
Key Results
Steady-State Performance
Quantity	Theoretical	Simulated
Average output voltage	12.000 V	11.9967 V
Average inductor current	5.000 A	4.9985 A
Peak-to-peak inductor-current ripple	1.000 A	1.0013 A
Peak-to-peak output-voltage ripple	53.19 mV	52.13 mV
The close agreement between the theoretical and simulated ripple values supports the steady-state design calculations under the near-ideal component assumptions.
Component Sensitivity
The influence of the inductor and output capacitor was investigated by varying their values while keeping the remaining nominal parameters fixed.
Inductance sweep
Inductance	Theoretical current ripple	Simulated current ripple
47 µH	2.5532 A	2.5623 A
120 µH	1.0000 A	1.0013 A
220 µH	0.5455 A	0.5458 A
470 µH	0.2553 A	0.2554 A
Capacitance sweep
Capacitance	Theoretical voltage ripple	Simulated voltage ripple
10 µF	250.00 mV	241.85 mV
22 µF	113.64 mV	111.17 mV
47 µF	53.19 mV	52.13 mV
100 µF	25.00 mV	24.50 mV
Increasing inductance reduces current ripple; increasing capacitance reduces output-voltage ripple, consistent with the ideal CCM relationships.
Dynamic Load-Step Response
At 10 ms, the load resistance is reduced from approximately 4.8 Ω to 2.4 Ω.
Metric	Simulated result
Output voltage before load step	11.9981 V
Output voltage after settling	11.9968 V
Minimum output voltage during transient	9.4014 V
Maximum output voltage during transient	12.8693 V
Voltage undershoot	2.5967 V (21.64%)
Voltage overshoot	0.8726 V (7.27%)
Inductor current before step	2.4994 A
Inductor current after settling	4.9934 A
Peak inductor current	6.3160 A
Settling time (±2% criterion, averaged voltage)	0.642 ms
The transient demonstrates the response of the simulated open-loop converter to a sudden increase in load. Closed-loop voltage regulation is outside the scope of this version.
Results and Figures
The `Results/` directory contains exported simulation plots, including:
`output_voltage_startup.png` — output-voltage startup response.
`inductor_current_startup.png` — inductor-current startup response.
`output_voltage_ripple.png` — steady-state output-voltage ripple.
`inductor_current_ripple.png` — steady-state inductor-current ripple.
`inductance_analysis.png` — influence of inductance.
`capacitance_analysis.png` — influence of capacitance.
`capacitance_average_voltage.png` — average output voltage during capacitance sweep.
`dynamic_voltage_response.png` — voltage response to a load step.
`dynamic_current_response.png` — current response to a load step.
`dynamic_settling_time.png` — settling-time analysis.
Numerical results may also be provided as CSV files in `Results/Data/`.
Efficiency Analysis — Work in Progress
The efficiency subsystem measures the converter input current and output voltage to estimate average input and output power:
$$P_{in}=\frac{1}{T}\int_{t_1}^{t_2}v_{in}(t)i_{in}(t),dt$$
$$P_{out}=\frac{1}{T}\int_{t_1}^{t_2}\frac{v_{out}^2(t)}{R},dt$$
$$\eta=\frac{P_{out}}{P_{in}}\times100%$$
Preliminary calculations using near-ideal switching components produced a small, nonphysical power-balance discrepancy. The measurement and numerical integration methods require further validation. Consequently, no efficiency figure is presented as a verified result. A realistic loss assessment would also require explicitly specified nonideal semiconductor and passive-component parameters.
Repository Structure
```text
DC-DC-Buck-Converter-MATLAB-Simulink/
├── Models/
│   └── buck.slx
├── Scripts/
│   └── [MATLAB analysis scripts]
├── Results/
│   ├── [simulation plots]
│   └── Data/
│       └── [optional CSV results]
├── Documentation/
│   └── [technical report PDF]
└── README.md
```
Items in square brackets describe planned or separately uploaded files; they are not required filenames.
Software Requirements and Reproducibility
MATLAB / Simulink (developed with R2025b).
Simscape and Simscape Electrical.
To inspect the project:
Clone or download the repository.
Open MATLAB and navigate to the project directory.
Open `Models/buck.slx`.
Inspect the three subsystems and their model parameters.
Run the desired subsystem and, where applicable, the corresponding MATLAB analysis script from `Scripts/`.
Note: Some analysis scripts may rely on model variables and logged signals. Reproducibility should be verified after all scripts are uploaded and their execution order is documented. The repository does not yet claim one-click execution.
Limitations and Future Work
Near-ideal semiconductor models do not provide a reliable prediction of real hardware efficiency.
The converter uses fixed-duty-cycle, open-loop control; transient output-voltage deviations are therefore not actively corrected.
The model does not yet include a validated thermal design or hardware measurements.
Potential extensions include a PI voltage controller, detailed conduction/switching loss models, and experimental verification.
Documentation
A detailed technical report covering the design assumptions, calculations, simulation methodology, results, and conclusions will be placed in `Documentation/` once finalized.
Author
Power electronics portfolio project — MATLAB/Simulink and Simscape Electrical.
