%% build_foc_model.m
% Script to programmatically build the PMSM FOC Simulink model

model_name = 'pmsm_foc';

% 1. Close system if already open, and create a new one
if bdIsLoaded(model_name)
    close_system(model_name, 0);
end
new_system(model_name);
open_system(model_name);

% Set model solver parameters
set_param(model_name, 'Solver', 'ode23t'); % Stiff trapezoidal solver (excellent for power electronics/motors)
set_param(model_name, 'MaxStep', '1e-4');    % Ensure step size is small enough for control loop
set_param(model_name, 'StopTime', 't_end');  % Sim time governed by setup_foc.m

disp('Creating block diagram components...');

%% Helper function for PI Controller Subsystem
% We define this inline using a local function at the bottom of the script.
% Let's create the PI subsystems for Speed, Current d, and Current q.

% Speed PI Subsystem (inputs: w_ref, w_meas -> output: iq_ref)
create_pi_subsystem(model_name, 'Speed_PI', 'Kpw', 'Kiw', 'iq_min', 'iq_max', [220, 115, 290, 175]);

% Current d PI Subsystem (inputs: id_ref, id_meas -> output: vd_ref)
create_pi_subsystem(model_name, 'Current_PI_d', 'Kpd', 'Kid', '-V_max', 'V_max', [420, 35, 490, 95]);

% Current q PI Subsystem (inputs: iq_ref, iq_meas -> output: vq_ref)
create_pi_subsystem(model_name, 'Current_PI_q', 'Kpq', 'Kiq', '-V_max', 'V_max', [420, 125, 490, 185]);


%% 2. Add Sources and Inputs
% Speed reference (Step from 0 to w_ref_rads)
add_block('simulink/Sources/Step', [model_name '/w_ref']);
set_param([model_name '/w_ref'], 'Time', 't_speed_step', 'After', 'w_ref_rads', 'Position', [30, 110, 60, 140]);

% Load torque (Step at t_load_step to load_torque_val)
add_block('simulink/Sources/Step', [model_name '/Tl']);
set_param([model_name '/Tl'], 'Time', 't_load_step', 'After', 'load_torque_val', 'Position', [550, 240, 580, 270]);

% Constant for id_ref = 0
add_block('simulink/Sources/Constant', [model_name '/id_ref']);
set_param([model_name '/id_ref'], 'Value', '0', 'Position', [340, 40, 370, 60]);


%% 3. Add Coordinate Transformations and Angle Calculations (MATLAB Function blocks)
% Forward Transforms (ia, ib, ic, theta_e -> id, iq)
add_block('simulink/User-Defined Functions/MATLAB Function', [model_name '/Forward_Transforms']);
set_param([model_name '/Forward_Transforms'], 'Position', [500, 350, 600, 420]);

% Inverse Transforms (vd_ref, vq_ref, theta_e -> va, vb, vc)
add_block('simulink/User-Defined Functions/MATLAB Function', [model_name '/Inverse_Transforms']);
set_param([model_name '/Inverse_Transforms'], 'Position', [540, 75, 640, 145]);

% Angle Calculation (theta_m -> theta_e)
add_block('simulink/User-Defined Functions/MATLAB Function', [model_name '/Angle_Calculation']);
set_param([model_name '/Angle_Calculation'], 'Position', [990, 155, 1050, 185]);


%% 4. Add PMSM Dynamics (MATLAB Function block)
add_block('simulink/User-Defined Functions/MATLAB Function', [model_name '/PMSM_Dynamics']);
set_param([model_name '/PMSM_Dynamics'], 'Position', [700, 95, 830, 225]);


%% 5. Add Integrators for Motor State Variables
add_block('simulink/Continuous/Integrator', [model_name '/Integrator_id']);
set_param([model_name '/Integrator_id'], 'InitialCondition', '0', 'Position', [880, 100, 900, 120]);

add_block('simulink/Continuous/Integrator', [model_name '/Integrator_iq']);
set_param([model_name '/Integrator_iq'], 'InitialCondition', '0', 'Position', [880, 130, 900, 150]);

add_block('simulink/Continuous/Integrator', [model_name '/Integrator_w']);
set_param([model_name '/Integrator_w'], 'InitialCondition', '0', 'Position', [880, 160, 910, 180]);

add_block('simulink/Continuous/Integrator', [model_name '/Integrator_theta']);
set_param([model_name '/Integrator_theta'], 'InitialCondition', '0', 'Position', [940, 160, 960, 180]);


%% 6. Add Utility Blocks (Gains, Muxes, Scopes, To Workspace, Memory)
% Memory blocks to break algebraic loop in feedback
add_block('simulink/Discrete/Memory', [model_name '/Memory_id']);
set_param([model_name '/Memory_id'], 'Position', [440, 300, 460, 320]);

add_block('simulink/Discrete/Memory', [model_name '/Memory_iq']);
set_param([model_name '/Memory_iq'], 'Position', [440, 330, 460, 350]);

% Gain to convert w_ref (rad/s) and w (rad/s) to RPM
add_block('simulink/Math Operations/Gain', [model_name '/Gain_w_RPM']);
set_param([model_name '/Gain_w_RPM'], 'Gain', '60/(2*pi)', 'Position', [990, 230, 1030, 260]);

add_block('simulink/Math Operations/Gain', [model_name '/Gain_w_ref_RPM']);
set_param([model_name '/Gain_w_ref_RPM'], 'Gain', '60/(2*pi)', 'Position', [120, 80, 160, 110]);

% Muxes for Scope
add_block('simulink/Signal Routing/Mux', [model_name '/Mux_w']);
set_param([model_name '/Mux_w'], 'Inputs', '2', 'Position', [1060, 220, 1065, 270]);

add_block('simulink/Signal Routing/Mux', [model_name '/Mux_dq']);
set_param([model_name '/Mux_dq'], 'Inputs', '2', 'Position', [1060, 290, 1065, 340]);

add_block('simulink/Signal Routing/Mux', [model_name '/Mux_abc']);
set_param([model_name '/Mux_abc'], 'Inputs', '3', 'Position', [1060, 360, 1065, 410]);

add_block('simulink/Signal Routing/Mux', [model_name '/Mux_T']);
set_param([model_name '/Mux_T'], 'Inputs', '2', 'Position', [1060, 430, 1065, 480]);

% Scope block
add_block('simulink/Sinks/Scope', [model_name '/Scope_Results']);
set_param([model_name '/Scope_Results'], 'NumInputPorts', '4', 'Position', [1110, 210, 1150, 490]);

% Add To Workspace blocks for robust data logging (avoiding Scope parameters differences)
add_block('simulink/Sinks/To Workspace', [model_name '/ToWS_w']);
set_param([model_name '/ToWS_w'], 'VariableName', 'w_data', 'SaveFormat', 'Timeseries', 'Position', [1110, 80, 1160, 100]);

add_block('simulink/Sinks/To Workspace', [model_name '/ToWS_dq']);
set_param([model_name '/ToWS_dq'], 'VariableName', 'dq_data', 'SaveFormat', 'Timeseries', 'Position', [1110, 110, 1160, 130]);

add_block('simulink/Sinks/To Workspace', [model_name '/ToWS_abc']);
set_param([model_name '/ToWS_abc'], 'VariableName', 'abc_data', 'SaveFormat', 'Timeseries', 'Position', [1110, 140, 1160, 160]);

add_block('simulink/Sinks/To Workspace', [model_name '/ToWS_T']);
set_param([model_name '/ToWS_T'], 'VariableName', 'T_data', 'SaveFormat', 'Timeseries', 'Position', [1110, 170, 1160, 190]);


%% 7. Write code into MATLAB Function blocks
rt = sfroot;

% Write Forward_Transforms script
forward_chart = rt.find('Path', [model_name '/Forward_Transforms'], '-isa', 'Stateflow.EMChart');
forward_code = sprintf([...
    'function [id, iq] = Forward_Transforms(ia, ib, ic, theta_e)\n' ...
    '    %% Explicitly assert input sizes\n' ...
    '    assert(isscalar(ia));\n' ...
    '    assert(isscalar(ib));\n' ...
    '    assert(isscalar(ic));\n' ...
    '    assert(isscalar(theta_e));\n' ...
    '    \n' ...
    '    %% Clarke Transformation (3-phase to stationary 2-phase)\n' ...
    '    ialpha = (2/3) * (ia - 0.5*ib - 0.5*ic);\n' ...
    '    ibeta = (2/3) * ((sqrt(3)/2)*ib - (sqrt(3)/2)*ic);\n' ...
    '    \n' ...
    '    %% Park Transformation (stationary 2-phase to rotating 2-phase)\n' ...
    '    id = ialpha * cos(theta_e) + ibeta * sin(theta_e);\n' ...
    '    iq = -ialpha * sin(theta_e) + ibeta * cos(theta_e);\n' ...
    'end\n']);
forward_chart.Script = forward_code;

% Write Inverse_Transforms script
inverse_chart = rt.find('Path', [model_name '/Inverse_Transforms'], '-isa', 'Stateflow.EMChart');
inverse_code = sprintf([...
    'function [va_ref, vb_ref, vc_ref] = Inverse_Transforms(vd_ref, vq_ref, theta_e)\n' ...
    '    %% Explicitly assert input sizes\n' ...
    '    assert(isscalar(vd_ref));\n' ...
    '    assert(isscalar(vq_ref));\n' ...
    '    assert(isscalar(theta_e));\n' ...
    '    \n' ...
    '    %% Inverse Park Transformation (rotating 2-phase to stationary 2-phase)\n' ...
    '    valpha = vd_ref * cos(theta_e) - vq_ref * sin(theta_e);\n' ...
    '    vbeta = vd_ref * sin(theta_e) + vq_ref * cos(theta_e);\n' ...
    '    \n' ...
    '    %% Inverse Clarke Transformation (stationary 2-phase to 3-phase) with Min-Max Injection (SVPWM)\n' ...
    '    va_sin = valpha;\n' ...
    '    vb_sin = -0.5 * valpha + (sqrt(3)/2) * vbeta;\n' ...
    '    vc_sin = -0.5 * valpha - (sqrt(3)/2) * vbeta;\n' ...
    '    \n' ...
    '    %% Space Vector PWM equivalent third-harmonic injection (using scalar comparisons for Coder compatibility)\n' ...
    '    max_val = va_sin;\n' ...
    '    if vb_sin > max_val, max_val = vb_sin; end\n' ...
    '    if vc_sin > max_val, max_val = vc_sin; end\n' ...
    '    \n' ...
    '    min_val = va_sin;\n' ...
    '    if vb_sin < min_val, min_val = vb_sin; end\n' ...
    '    if vc_sin < min_val, min_val = vc_sin; end\n' ...
    '    \n' ...
    '    v_zero = 0.5 * (max_val + min_val);\n' ...
    '    va_ref = va_sin - v_zero;\n' ...
    '    vb_ref = vb_sin - v_zero;\n' ...
    '    vc_ref = vc_sin - v_zero;\n' ...
    'end\n']);
inverse_chart.Script = inverse_code;

% Write Angle_Calculation script
angle_chart = rt.find('Path', [model_name '/Angle_Calculation'], '-isa', 'Stateflow.EMChart');
angle_code = sprintf([...
    'function theta_e = Angle_Calculation(theta_m)\n' ...
    '    assert(isscalar(theta_m));\n' ...
    '    p = 4; %% Number of pole pairs\n' ...
    '    theta_e = mod(p * theta_m, 2*pi);\n' ...
    'end\n']);
angle_chart.Script = angle_code;

% Write PMSM_Dynamics script
pmsm_chart = rt.find('Path', [model_name '/PMSM_Dynamics'], '-isa', 'Stateflow.EMChart');
pmsm_code = sprintf([...
    'function [did_dt, diq_dt, dw_dt, Te, ia, ib, ic] = PMSM_Dynamics(va, vb, vc, id, iq, w, theta_e, Tl)\n' ...
    '    %% Assert sizes of inputs\n' ...
    '    assert(isscalar(va));\n' ...
    '    assert(isscalar(vb));\n' ...
    '    assert(isscalar(vc));\n' ...
    '    assert(isscalar(id));\n' ...
    '    assert(isscalar(iq));\n' ...
    '    assert(isscalar(w));\n' ...
    '    assert(isscalar(theta_e));\n' ...
    '    assert(isscalar(Tl));\n' ...
    '    \n' ...
    '    %% Local definition of PMSM parameters for robust compilation\n' ...
    '    Rs = 2.87;          %% Stator resistance (ohms)\n' ...
    '    Ld = 0.0085;        %% d-axis inductance (Henries)\n' ...
    '    Lq = 0.0085;        %% q-axis inductance (Henries)\n' ...
    '    psi_m = 0.175;      %% Permanent magnet flux linkage (V*s/rad)\n' ...
    '    J = 0.0008;         %% Rotor moment of inertia (kg*m^2)\n' ...
    '    B = 0.001;          %% Viscous friction coefficient (N*m*s/rad)\n' ...
    '    p = 4;              %% Number of pole pairs\n' ...
    '    \n' ...
    '    %% 2. Transform input 3-phase voltages to d-q frame\n' ...
    '    valpha = (2/3) * (va - 0.5*vb - 0.5*vc);\n' ...
    '    vbeta = (2/3) * ((sqrt(3)/2)*vb - (sqrt(3)/2)*vc);\n' ...
    '    \n' ...
    '    vd = valpha * cos(theta_e) + vbeta * sin(theta_e);\n' ...
    '    vq = -valpha * sin(theta_e) + vbeta * cos(theta_e);\n' ...
    '    \n' ...
    '    %% 3. Stator Current Derivatives (d-q frame)\n' ...
    '    we = p * w;  %% Electrical speed (rad/s)\n' ...
    '    did_dt = (1/Ld) * (vd - Rs * id + we * Lq * iq);\n' ...
    '    diq_dt = (1/Lq) * (vq - Rs * iq - we * Ld * id - we * psi_m);\n' ...
    '    \n' ...
    '    %% 4. Torque Production\n' ...
    '    Te = 1.5 * p * (psi_m * iq + (Ld - Lq) * id * iq);\n' ...
    '    \n' ...
    '    %% 5. Rotor Speed Derivative\n' ...
    '    dw_dt = (1/J) * (Te - Tl - B * w);\n' ...
    '    \n' ...
    '    %% 6. Convert d-q currents back to 3-phase stator currents\n' ...
    '    ialpha = id * cos(theta_e) - iq * sin(theta_e);\n' ...
    '    ibeta = id * sin(theta_e) + iq * cos(theta_e);\n' ...
    '    \n' ...
    '    ia = ialpha;\n' ...
    '    ib = -0.5 * ialpha + (sqrt(3)/2) * ibeta;\n' ...
    '    ic = -0.5 * ialpha - (sqrt(3)/2) * ibeta;\n' ...
    'end\n']);
pmsm_chart.Script = pmsm_code;


%% 8. Connect Blocks in Model
disp('Wiring system blocks...');

% Speed Loop Connections
add_line(model_name, 'w_ref/1', 'Speed_PI/1');
add_line(model_name, 'Integrator_w/1', 'Speed_PI/2');

% Current d Loop Connections (Forward_Transforms -> Memory_id -> Current_PI_d)
add_line(model_name, 'id_ref/1', 'Current_PI_d/1');
add_line(model_name, 'Forward_Transforms/1', 'Memory_id/1');
add_line(model_name, 'Memory_id/1', 'Current_PI_d/2');

% Current q Loop Connections (Speed_PI -> Current_PI_q, Forward_Transforms -> Memory_iq -> Current_PI_q)
add_line(model_name, 'Speed_PI/1', 'Current_PI_q/1');
add_line(model_name, 'Forward_Transforms/2', 'Memory_iq/1');
add_line(model_name, 'Memory_iq/1', 'Current_PI_q/2');

% Angle calculation path
add_line(model_name, 'Integrator_theta/1', 'Angle_Calculation/1');

% Angle feedback to Inverse Park, Forward Transforms and PMSM Dynamics
add_line(model_name, 'Angle_Calculation/1', 'Inverse_Transforms/3');
add_line(model_name, 'Angle_Calculation/1', 'Forward_Transforms/4');
add_line(model_name, 'Angle_Calculation/1', 'PMSM_Dynamics/7');

% Inverse Park to PMSM Dynamics Connections
add_line(model_name, 'Inverse_Transforms/1', 'PMSM_Dynamics/1');
add_line(model_name, 'Inverse_Transforms/2', 'PMSM_Dynamics/2');
add_line(model_name, 'Inverse_Transforms/3', 'PMSM_Dynamics/3');

% Integrator State Feedbacks to PMSM Dynamics
add_line(model_name, 'Integrator_id/1', 'PMSM_Dynamics/4');
add_line(model_name, 'Integrator_iq/1', 'PMSM_Dynamics/5');
add_line(model_name, 'Integrator_w/1', 'PMSM_Dynamics/6');

% Load Torque Connection
add_line(model_name, 'Tl/1', 'PMSM_Dynamics/8');

% Integrator Input Connections from derivatives
add_line(model_name, 'PMSM_Dynamics/1', 'Integrator_id/1');
add_line(model_name, 'PMSM_Dynamics/2', 'Integrator_iq/1');
add_line(model_name, 'PMSM_Dynamics/3', 'Integrator_w/1');
add_line(model_name, 'Integrator_w/1', 'Integrator_theta/1');

% Phase Currents feedback to Forward Transforms
add_line(model_name, 'PMSM_Dynamics/5', 'Forward_Transforms/1');
add_line(model_name, 'PMSM_Dynamics/6', 'Forward_Transforms/2');
add_line(model_name, 'PMSM_Dynamics/7', 'Forward_Transforms/3');


%% 9. Connect Scope and To Workspace Inputs
% Port 1: Speed Tracking (w_ref and w)
add_line(model_name, 'Integrator_w/1', 'Gain_w_RPM/1');
add_line(model_name, 'w_ref/1', 'Gain_w_ref_RPM/1');
add_line(model_name, 'Gain_w_ref_RPM/1', 'Mux_w/1');
add_line(model_name, 'Gain_w_RPM/1', 'Mux_w/2');
add_line(model_name, 'Mux_w/1', 'Scope_Results/1');
add_line(model_name, 'Mux_w/1', 'ToWS_w/1');

% Port 2: Currents id, iq (using Memory outputs to keep scope in sync and robust)
add_line(model_name, 'Memory_id/1', 'Mux_dq/1');
add_line(model_name, 'Memory_iq/1', 'Mux_dq/2');
add_line(model_name, 'Mux_dq/1', 'Scope_Results/2');
add_line(model_name, 'Mux_dq/1', 'ToWS_dq/1');

% Port 3: Currents ia, ib, ic
add_line(model_name, 'PMSM_Dynamics/5', 'Mux_abc/1');
add_line(model_name, 'PMSM_Dynamics/6', 'Mux_abc/2');
add_line(model_name, 'PMSM_Dynamics/7', 'Mux_abc/3');
add_line(model_name, 'Mux_abc/1', 'Scope_Results/3');
add_line(model_name, 'Mux_abc/1', 'ToWS_abc/1');

% Port 4: Torques Te, Tl (Te is output 4, Tl is Step output)
add_line(model_name, 'PMSM_Dynamics/4', 'Mux_T/1');
add_line(model_name, 'Tl/1', 'Mux_T/2');
add_line(model_name, 'Mux_T/1', 'Scope_Results/4');
add_line(model_name, 'Mux_T/1', 'ToWS_T/1');


%% 10. Save and Clean Up
save_system(model_name);
disp('Simulink FOC PMSM model built and saved successfully as pmsm_foc.slx.');


%% Inline Subsystem Building Helper Function
function create_pi_subsystem(modelName, subPath, Kp_val, Ki_val, sat_min, sat_max, pos)
    % Create Subsystem Block
    sub_block_path = [modelName '/' subPath];
    add_block('simulink/Ports & Subsystems/Subsystem', sub_block_path);
    set_param(sub_block_path, 'Position', pos);
    
    % Clear default blocks and lines inside the subsystem
    try
        delete_line(sub_block_path, 'In1/1', 'Out1/1');
    catch
    end
    try
        delete_block([sub_block_path '/In1']);
    catch
    end
    try
        delete_block([sub_block_path '/Out1']);
    catch
    end
    
    % Add Internal Blocks
    add_block('simulink/Ports & Subsystems/In1', [sub_block_path '/In1']);
    set_param([sub_block_path '/In1'], 'Position', [50, 100, 80, 120]);
    
    % Only add a second Inport if this is a Current PI or Speed PI with multi-inputs
    % For Speed PI: In1 = w_ref, In2 = w_meas (Sum inside)
    % For Current PI: In1 = i_ref, In2 = i_meas (Sum inside)
    add_block('simulink/Ports & Subsystems/In1', [sub_block_path '/In2']);
    set_param([sub_block_path '/In2'], 'Position', [50, 150, 80, 170]);
    
    % Sum block for error: In1 - In2
    add_block('simulink/Math Operations/Sum', [sub_block_path '/Sum_err']);
    set_param([sub_block_path '/Sum_err'], 'IconShape', 'round', 'Inputs', '|+|-', 'Position', [120, 100, 140, 120]);
    
    add_block('simulink/Math Operations/Gain', [sub_block_path '/Kp']);
    set_param([sub_block_path '/Kp'], 'Gain', Kp_val, 'Position', [180, 60, 220, 90]);
    
    add_block('simulink/Math Operations/Gain', [sub_block_path '/Ki']);
    set_param([sub_block_path '/Ki'], 'Gain', Ki_val, 'Position', [180, 130, 220, 160]);
    
    add_block('simulink/Continuous/Integrator', [sub_block_path '/Integrator']);
    set_param([sub_block_path '/Integrator'], 'Position', [250, 130, 280, 160]);
    
    add_block('simulink/Math Operations/Sum', [sub_block_path '/Sum_PI']);
    set_param([sub_block_path '/Sum_PI'], 'Inputs', '++', 'Position', [330, 95, 350, 125]);
    
    add_block('simulink/Discontinuities/Saturation', [sub_block_path '/Saturation']);
    set_param([sub_block_path '/Saturation'], 'LowerLimit', sat_min, 'UpperLimit', sat_max, 'Position', [380, 95, 410, 125]);
    
    add_block('simulink/Ports & Subsystems/Out1', [sub_block_path '/Out1']);
    set_param([sub_block_path '/Out1'], 'Position', [450, 100, 480, 120]);
    
    % Wire Subsystem Internally
    add_line(sub_block_path, 'In1/1', 'Sum_err/1');
    add_line(sub_block_path, 'In2/1', 'Sum_err/2');
    add_line(sub_block_path, 'Sum_err/1', 'Kp/1');
    add_line(sub_block_path, 'Sum_err/1', 'Ki/1');
    add_line(sub_block_path, 'Ki/1', 'Integrator/1');
    add_line(sub_block_path, 'Kp/1', 'Sum_PI/1');
    add_line(sub_block_path, 'Integrator/1', 'Sum_PI/2');
    add_line(sub_block_path, 'Sum_PI/1', 'Saturation/1');
    add_line(sub_block_path, 'Saturation/1', 'Out1/1');
end
