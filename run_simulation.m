%% run_simulation.m
% Script to run the PMSM FOC simulation and plot the results
clear;
clc;
close all;

%% 1. Initialize parameters and build model
setup_foc;
build_foc_model;

%% 2. Run simulation
disp('Running FOC PMSM Simulation...');
simOut = sim('pmsm_foc');
disp('Simulation completed successfully.');

%% 3. Extract logged data
vars = simOut.who;
if ~any(strcmp(vars, 'w_data')) || ~any(strcmp(vars, 'dq_data')) || ~any(strcmp(vars, 'abc_data')) || ~any(strcmp(vars, 'T_data'))
    error('Could not find logged data in simulation output. Check if To Workspace blocks are configured.');
end

w_ts = simOut.get('w_data');
dq_ts = simOut.get('dq_data');
abc_ts = simOut.get('abc_data');
T_ts = simOut.get('T_data');

t = w_ts.Time;

% Extract signals
% Port 1: Speed reference & Measured speed [RPM]
w_ref_rpm = w_ts.Data(:, 1);
w_meas_rpm = w_ts.Data(:, 2);

% Port 2: id and iq currents [A]
id_meas = dq_ts.Data(:, 1);
iq_meas = dq_ts.Data(:, 2);

% Port 3: ia, ib, ic phase currents [A]
ia = abc_ts.Data(:, 1);
ib = abc_ts.Data(:, 2);
ic = abc_ts.Data(:, 3);

% Port 4: Te and Tl torques [N*m]
Te = T_ts.Data(:, 1);
Tl = T_ts.Data(:, 2);

%% 4. Plot Results
figure('Name', 'PMSM Field-Oriented Control (FOC) Results', 'Color', [1 1 1], 'Position', [100, 100, 1000, 800]);

% Modern Color Palette
color_ref = [0.45, 0.45, 0.45];     % Dark Gray
color_meas = [0.00, 0.45, 0.74];    % Premium Blue
color_q = [0.85, 0.33, 0.10];       % Muted Orange
color_d = [0.93, 0.69, 0.13];       % Muted Yellow
color_phaseA = [0.64, 0.08, 0.18];  % Muted Red
color_phaseB = [0.47, 0.67, 0.19];  % Greenish
color_phaseC = [0.49, 0.18, 0.56];  % Muted Purple

% Subplot 1: Speed Tracking
subplot(4, 1, 1);
plot(t, w_ref_rpm, '--', 'Color', color_ref, 'LineWidth', 1.5); hold on;
plot(t, w_meas_rpm, '-', 'Color', color_meas, 'LineWidth', 2);
grid on;
ylabel('Speed (RPM)', 'FontWeight', 'bold');
title('Field-Oriented Control (FOC) of PMSM: Simulation Results', 'FontSize', 14, 'FontWeight', 'bold');
legend('Reference', 'Actual', 'Location', 'best');
set(gca, 'FontSize', 10, 'GridLineStyle', ':', 'GridAlpha', 0.6);

% Subplot 2: Currents (id, iq)
subplot(4, 1, 2);
plot(t, id_meas, '-', 'Color', color_d, 'LineWidth', 1.5); hold on;
plot(t, iq_meas, '-', 'Color', color_q, 'LineWidth', 1.5);
grid on;
ylabel('Current (A)', 'FontWeight', 'bold');
legend('i_d (Flux)', 'i_q (Torque)', 'Location', 'best');
set(gca, 'FontSize', 10, 'GridLineStyle', ':', 'GridAlpha', 0.6);

% Subplot 3: Torque Response (Te, Tl)
subplot(4, 1, 3);
plot(t, Te, '-', 'Color', color_meas, 'LineWidth', 1.8); hold on;
plot(t, Tl, '--', 'Color', color_ref, 'LineWidth', 1.5);
grid on;
ylabel('Torque (N*m)', 'FontWeight', 'bold');
legend('Electromagnetic T_e', 'Load Torque T_L', 'Location', 'best');
set(gca, 'FontSize', 10, 'GridLineStyle', ':', 'GridAlpha', 0.6);

% Subplot 4: Stator Phase Currents (ia, ib, ic)
subplot(4, 1, 4);
plot(t, ia, '-', 'Color', color_phaseA, 'LineWidth', 1.2); hold on;
plot(t, ib, '-', 'Color', color_phaseB, 'LineWidth', 1.2);
plot(t, ic, '-', 'Color', color_phaseC, 'LineWidth', 1.2);
grid on;
xlabel('Time (seconds)', 'FontWeight', 'bold');
ylabel('Phase Current (A)', 'FontWeight', 'bold');
legend('i_a', 'i_b', 'i_c', 'Location', 'best');
set(gca, 'FontSize', 10, 'GridLineStyle', ':', 'GridAlpha', 0.6);

% Save the figure as a PNG image in the workspace directory
output_img_path = fullfile(pwd, 'foc_simulation_results.png');
saveas(gcf, output_img_path);
fprintf('Simulation results plot saved successfully to: %s\n', output_img_path);
