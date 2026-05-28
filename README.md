# Permanent Magnet Synchronous Motor (PMSM) Field-Oriented Control (FOC)

A high-fidelity MATLAB and Simulink simulation of a Field-Oriented Control (FOC) vector system for a Permanent Magnet Synchronous Motor (PMSM).

## Project Structure
- `setup_foc.m`: Initializes parameters (motor resistance, inductance, flux linkage, inertia) and tunes speed/current PI controller loops.
- `build_foc_model.m`: Programmatically constructs the Simulink model block diagram (`pmsm_foc.slx`), configures Solver/Execution settings, and wires blocks together.
- `run_simulation.m`: Runs the FOC model, logs mechanical/electrical signals, and plots dynamic performance.
- `create_intro_video.m`: Script to generate visual animations and videos showcasing simulation outputs.

## Key Features
- **Closed-Loop Speed Control**: Cascaded control loop design using critically damped PI regulators.
- **SVPWM equivalent Modulation**: Space Vector Pulse Width Modulation representation.
- **Clarke & Park Transforms**: Direct and quadrature ($d$-$q$) axis decoupling ($i_d = 0$ tracking).
- **Algebraic Loop Resolution**: Structured feedback paths and state memory placement for reliable, error-free Simulink compilations.
