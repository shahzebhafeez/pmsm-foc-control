% MATLAB Script: Generate Portfolio Intro Video (60 seconds, 720p HD, 20 fps)
disp('Initializing Video Writer...');

% Setup video parameters
filename = 'intro.mp4';
fps = 20;
duration = 60;
total_frames = fps * duration;

% Create VideoWriter object
v = VideoWriter(filename, 'MPEG-4');
v.FrameRate = fps;
v.Quality = 95;
open(v);

% Setup figure (headless mode)
fig = figure('Visible', 'off', 'Position', [100, 100, 1280, 720], 'Color', [0.03, 0.03, 0.05]);
set(fig, 'DoubleBuffer', 'on');

% Create axis covering full screen
ax = axes('Position', [0 0 1 1], 'Color', 'none', 'XColor', 'none', 'YColor', 'none');
xlim(ax, [0, 200]);
ylim(ax, [0, 112.5]);
hold(ax, 'on');

% Main loop
disp('Rendering frames...');
tic;

for f = 1:total_frames
    sec = f / fps;
    cla(ax);
    
    % 1. Draw Faint Grid Background (all scenes)
    for gx = 20:20:180
        line(ax, [gx, gx], [0, 112.5], 'Color', [0.06, 0.06, 0.1], 'LineWidth', 0.5);
    end
    for gy = 15:15:100
        line(ax, [0, 200], [gy, gy], 'Color', [0.06, 0.06, 0.1], 'LineWidth', 0.5);
    end
    
    % 2. Scene-Specific Rendering
    if sec <= 10
        % --- SCENE 1: The Hook (0 - 10s) ---
        % Draw rotating Z-axis wireframe cylinder in the center-right (x=140, y=56)
        theta = 2 * pi * sec * 0.05;
        R = [cos(theta), -sin(theta), 0; sin(theta), cos(theta), 0; 0, 0, 1];
        
        % Cylinder vertices
        [xc, yc, zc] = cylinder(25, 20);
        for k = 1:size(xc,1)
            for j = 1:size(xc,2)
                rot = R * [xc(k,j); yc(k,j); zc(k,j)*30 - 15];
                % Parallel projection onto XY
                xc(k,j) = rot(1)*0.8 - rot(3)*0.2 + 140;
                yc(k,j) = rot(2)*0.8 - rot(3)*0.05 + 56.25;
            end
        end
        
        % Draw grid lines of cylinder
        for k = 1:size(xc, 1)
            plot(ax, xc(k,:), yc(k,:), 'Color', [0.05, 0.4, 0.8], 'LineWidth', 1);
        end
        for j = 1:size(xc, 2)
            plot(ax, xc(:,j), yc(:,j), 'Color', [0.05, 0.4, 0.8], 'LineWidth', 1);
        end
        
        % Left side Kinetic Typography
        if sec >= 2
            text(ax, 20, 68, 'THE PHYSICAL WORLD', 'FontName', 'Arial', 'FontSize', 30, 'FontWeight', 'bold', 'Color', [1 1 1]);
        end
        if sec >= 5
            text(ax, 20, 52, 'IS DRIVEN BY CODE.', 'FontName', 'Arial', 'FontSize', 30, 'FontWeight', 'bold', 'Color', [0 0.65 1]);
        end
        
        % Voiceover cue at bottom
        text(ax, 100, 15, '"Every motor that spins, every sensor that measures, every device that connects... runs on hardware-level logic."', ...
            'FontName', 'Arial', 'FontSize', 12, 'FontAngle', 'italic', 'Color', [0.6 0.6 0.6], 'HorizontalAlignment', 'center');
            
    elseif sec > 10 && sec <= 25
        % --- SCENE 2: Control Systems (10 - 25s) ---
        % Stator ring (x=140, y=56)
        rectangle(ax, 'Position', [105, 21.25, 70, 70], 'Curvature', [1, 1], 'EdgeColor', [0.1, 0.4, 0.8], 'LineWidth', 2);
        % Inner rotor
        rectangle(ax, 'Position', [125, 41.25, 30, 30], 'Curvature', [1, 1], 'EdgeColor', [0.05, 0.6, 1], 'LineWidth', 1.5, 'FaceColor', [0.05, 0.1, 0.2]);
        
        % Rotating space vector
        theta_foc = 2 * pi * (sec - 10) * 0.15;
        line(ax, [140, 140 + 32*cos(theta_foc)], [56.25, 56.25 + 32*sin(theta_foc)], 'Color', [0, 0.8, 1], 'LineWidth', 3);
        
        % Scrolling wave representing currents (x=20 to 90, center y=35)
        wx = linspace(20, 90, 100);
        wy = 35 + 15 * sin(wx * 0.1 - (sec - 10) * 6);
        plot(ax, wx, wy, 'Color', [0, 0.8, 1], 'LineWidth', 2);
        
        % Text Details
        text(ax, 20, 78, 'CLOSED-LOOP CONTROL', 'FontName', 'Arial', 'FontSize', 24, 'FontWeight', 'bold', 'Color', [1 1 1]);
        text(ax, 20, 64, 'FIELD-ORIENTED CONTROL', 'FontName', 'Arial', 'FontSize', 18, 'Color', [0.7 0.7 0.7]);
        text(ax, 20, 50, 'MATLAB & SIMULINK', 'FontName', 'Arial', 'FontSize', 18, 'FontWeight', 'bold', 'Color', [0.88, 0.35, 0.07]);
        
        % Voiceover cue at bottom
        text(ax, 100, 15, '"I am an Electronics Engineer from NUST, specializing in mathematical modeling and simulation. I bridge control theory and physical machinery."', ...
            'FontName', 'Arial', 'FontSize', 11, 'FontAngle', 'italic', 'Color', [0.6 0.6 0.6], 'HorizontalAlignment', 'center');
            
    elseif sec > 25 && sec <= 40
        % --- SCENE 3: Digital Logic & FPGAs (25 - 40s) ---
        % Draw Register File & ALU block diagram at x=140
        % ALU (V-shape polygon)
        alu_x = [115, 125, 125, 115, 115, 120];
        alu_y = [70, 65, 47.5, 42.5, 52.5, 56.25];
        patch(ax, alu_x, alu_y, [0.05, 0.15, 0.3], 'EdgeColor', [0.05, 0.6, 1], 'LineWidth', 1.5);
        text(ax, 120, 56.25, 'ALU', 'FontName', 'Arial', 'FontSize', 9, 'FontWeight', 'bold', 'Color', [0 0.8 1]);
        
        % Register file
        rectangle(ax, 'Position', [145, 42.5, 30, 27.5], 'EdgeColor', [0.1, 0.4, 0.8], 'LineWidth', 1.5, 'FaceColor', [0.05, 0.05, 0.1]);
        text(ax, 160, 56.25, 'REG_FILE', 'FontName', 'Arial', 'FontSize', 8, 'Color', [1 1 1], 'HorizontalAlignment', 'center');
        
        % Shifting bits animation
        bit_x = 145 - 25 * mod((sec - 25)*1.5, 1);
        bit_y = 56.25 + 4 * sin(sec * 12);
        if mod(floor((sec-25)*1.5), 2) == 0
            text(ax, bit_x, bit_y, '1', 'FontName', 'Arial', 'FontSize', 10, 'Color', [0 0.8 0.4]);
        else
            text(ax, bit_x, bit_y, '0', 'FontName', 'Arial', 'FontSize', 10, 'Color', [0 0.8 0.4]);
        end
        
        % Clock signal at bottom-left
        cx = linspace(20, 95, 100);
        cy = 30 + 10 * square(cx * 0.2 - (sec - 25) * 8);
        plot(ax, cx, cy, 'Color', [0, 0.8, 0.4], 'LineWidth', 2);
        
        % Text Details
        text(ax, 20, 78, 'SYNTHESIZING DIGITAL LOGIC', 'FontName', 'Arial', 'FontSize', 24, 'FontWeight', 'bold', 'Color', [1 1 1]);
        text(ax, 20, 64, 'CUSTOM RV32I PROCESSOR CORES', 'FontName', 'Arial', 'FontSize', 18, 'Color', [0.7 0.7 0.7]);
        text(ax, 20, 50, 'VERILOG & INTEL CYCLONE FPGA', 'FontName', 'Arial', 'FontSize', 18, 'FontWeight', 'bold', 'Color', [0, 0.8, 0.4]);
        
        % Voiceover cue at bottom
        text(ax, 100, 15, '"I design custom processor cores in Verilog, verify logic dynamics in ModelSim, and compile hardware architectures directly onto Cyclone FPGAs."', ...
            'FontName', 'Arial', 'FontSize', 11, 'FontAngle', 'italic', 'Color', [0.6 0.6 0.6], 'HorizontalAlignment', 'center');
            
    elseif sec > 40 && sec <= 50
        % --- SCENE 4: PCB Design (40 - 50s) ---
        % PCB Board Green Canvas at x=140
        rectangle(ax, 'Position', [105, 21.25, 70, 70], 'FaceColor', [0.03, 0.12, 0.08], 'EdgeColor', [0.1, 0.6, 0.4], 'LineWidth', 3);
        
        % Draw SMD Pads
        rectangle(ax, 'Position', [132.5, 48.75, 15, 15], 'EdgeColor', [0.85, 0.7, 0.2], 'LineWidth', 1.5, 'FaceColor', [0.2, 0.2, 0.25]);
        
        % Growing Trace Lines
        trace_progress = (sec - 40) / 10;
        pts = [115, 35; 130, 50; 140, 50; 140, 56.25];
        n_pts = size(pts, 1);
        
        % Draw trace dynamically based on progress
        curr_len = trace_progress * (n_pts - 1);
        idx = floor(curr_len) + 1;
        if idx >= n_pts
            plot(ax, pts(:,1), pts(:,2), 'Color', [0.1, 0.8, 0.5], 'LineWidth', 2.5);
        else
            plot(ax, pts(1:idx,1), pts(1:idx,2), 'Color', [0.1, 0.8, 0.5], 'LineWidth', 2.5);
            rem = curr_len - (idx - 1);
            x_next = pts(idx, 1) + rem * (pts(idx+1, 1) - pts(idx, 1));
            y_next = pts(idx, 2) + rem * (pts(idx+1, 2) - pts(idx, 2));
            plot(ax, [pts(idx,1), x_next], [pts(idx,2), y_next], 'Color', [0.1, 0.8, 0.5], 'LineWidth', 2.5);
        end
        
        % Text Details
        text(ax, 20, 78, 'ROUTING HIGH-SPEED COPPER', 'FontName', 'Arial', 'FontSize', 24, 'FontWeight', 'bold', 'Color', [1 1 1]);
        text(ax, 20, 64, 'MULTILAYER SCHEMATICS LAYOUT', 'FontName', 'Arial', 'FontSize', 18, 'Color', [0.7 0.7 0.7]);
        text(ax, 20, 50, 'KiCAD DESIGN & INTEGRITY', 'FontName', 'Arial', 'FontSize', 18, 'FontWeight', 'bold', 'Color', [0.1, 0.8, 0.5]);
        
        % Voiceover cue at bottom
        text(ax, 100, 15, '"Then, I bring it to copper. Designing schematics and routing multi-layer high-speed printed circuit boards with signal and power integrity."', ...
            'FontName', 'Arial', 'FontSize', 11, 'FontAngle', 'italic', 'Color', [0.6 0.6 0.6], 'HorizontalAlignment', 'center');
            
    else
        % --- SCENE 5: Outro (50 - 60s) ---
        % Glowing circles pulsing
        r_pulse1 = 10 + 60 * mod(sec - 50, 3) / 3;
        r_pulse2 = 10 + 60 * mod(sec - 48.5, 3) / 3;
        
        % Only draw circles inside limits
        rectangle(ax, 'Position', [140 - r_pulse1/2, 56.25 - r_pulse1/2, r_pulse1, r_pulse1], ...
            'Curvature', [1 1], 'EdgeColor', [0.05, 0.5, 1, max(0, 1 - (r_pulse1/60))], 'LineWidth', 1.5);
        rectangle(ax, 'Position', [140 - r_pulse2/2, 56.25 - r_pulse2/2, r_pulse2, r_pulse2], ...
            'Curvature', [1 1], 'EdgeColor', [0.05, 0.5, 1, max(0, 1 - (r_pulse2/60))], 'LineWidth', 1);
        
        % Central glowing core
        circle_h = rectangle(ax, 'Position', [135, 51.25, 10, 10], 'Curvature', [1, 1], 'EdgeColor', 'none', 'FaceColor', [0, 0.8, 1]);
        
        % Text Details (Centered)
        text(ax, 100, 78, "LET'S CO-DESIGN THE FUTURE.", 'FontName', 'Arial', 'FontSize', 28, 'FontWeight', 'bold', 'Color', [1 1 1], 'HorizontalAlignment', 'center');
        text(ax, 100, 60, "ELECTRONICS & EMBEDDED SYSTEMS ENGINEER | NUST EE", 'FontName', 'Arial', 'FontSize', 15, 'Color', [0.7 0.7 0.7], 'HorizontalAlignment', 'center');
        text(ax, 100, 42, "portfolio-ruddy-eight-59.vercel.app", 'FontName', 'Arial', 'FontSize', 18, 'FontWeight', 'bold', 'Color', [0 0.8 1], 'HorizontalAlignment', 'center');
        
        % Voiceover cue at bottom
        text(ax, 100, 15, '"I am ready to build the next breakthrough. Explore my full work at my live portfolio, and let''s collaborate."', ...
            'FontName', 'Arial', 'FontSize', 11, 'FontAngle', 'italic', 'Color', [0.6 0.6 0.6], 'HorizontalAlignment', 'center');
    end
    
    % Draw progress timeline at the very bottom
    line(ax, [0, 200], [2, 2], 'Color', [0.1, 0.1, 0.15], 'LineWidth', 4);
    line(ax, [0, (sec / 60) * 200], [2, 2], 'Color', [0, 0.8, 1], 'LineWidth', 4);
    
    % Draw frame and record
    drawnow;
    F = getframe(fig);
    writeVideo(v, F);
    
    % Print progress every 5 seconds
    if mod(sec, 5) == 0
        fprintf('Completed %d / 60 seconds...\n', sec);
    end
end

close(v);
close(fig);
elapsed_time = toc;
fprintf('Done! Video created in %.2f seconds.\n', elapsed_time);
