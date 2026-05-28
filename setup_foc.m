%% setup_foc.m
% Initialization script for PMSM Field-Oriented Control (FOC) simulation
clear;
clc;

%% 1. PMSM Motor Parameters
% Motor parameter source: Typical industrial medium-size PMSM
p = 4;              % Number of pole pairs
Rs = 2.87;          % Stator resistance (ohms)
Ld = 0.0085;        % d-axis inductance (Henries)
Lq = 0.0085;        % q-axis inductance (Henries)
psi_m = 0.175;      % Permanent magnet flux linkage (V*s/rad)
J = 0.0008;         % Rotor moment of inertia (kg*m^2)
B = 0.001;          % Viscous friction coefficient (N*m*s/rad)

% Calculated torque constant
Kt = 1.5 * p * psi_m; % Torque constant (N*m/A)

%% 2. Inverter and Power Stage
Vdc = 300;          % DC link voltage (V)
f_sw = 10000;       % Switching frequency (Hz)
Ts = 1e-5;          % Simulation sample time (seconds) - 10us for solver
Ts_ctrl = 1e-4;     % Controller execution period (seconds) - 100us (10kHz)

%% 3. Control Loop Tuning (PI Controllers)
% Current loop tuning (using pole-zero cancellation)
% Desired current loop time constant (bandwidth of ~1000 rad/s)
tau_i = 0.001;      % 1 ms response time
Kpd = Ld / tau_i;   % Proportional gain (d-axis)
Kid = Rs / tau_i;   % Integral gain (d-axis)

Kpq = Lq / tau_i;   % Proportional gain (q-axis)
Kiq = Rs / tau_i;   % Integral gain (q-axis)

% Speed loop tuning (symmetric optimum or standard 2nd order tuning)
% Desired speed loop bandwidth (omega_n = 50 rad/s)
omega_n_speed = 50; 
zeta_speed = 1.0;   % Critically damped (no overshoot)

Kpw = (2 * zeta_speed * omega_n_speed * J) / Kt;
Kiw = (omega_n_speed^2 * J) / Kt;

% Controller saturation limits
iq_max = 10;        % Maximum q-axis current (A)
iq_min = -10;       % Minimum q-axis current (A)
id_max = 5;         % Maximum d-axis current (A)
id_min = -5;        % Minimum d-axis current (A)

% Voltage limit based on DC Link (using Space Vector PWM limit Vdc/sqrt(3))
V_max = Vdc / sqrt(3);

%% 4. Simulation Profiles
% Speed reference step
t_speed_step = 0.0;
speed_step_val = 1500; % Speed command in RPM

% Convert speed reference to rad/s (mechanical)
w_ref_rads = speed_step_val * (2*pi/60);

% Load torque step
t_load_step = 0.4;
load_torque_val = 2.0; % Load torque (N*m)

% Simulation duration
t_end = 0.8;

disp('FOC PMSM Parameters initialized successfully:');
fprintf('  Kt (Torque Constant): %.4f N*m/A\n', Kt);
fprintf('  Current PI: Kp = %.4f, Ki = %.4f\n', Kpq, Kiq);
fprintf('  Speed PI:   Kp = %.4f, Ki = %.4f\n', Kpw, Kiw);
