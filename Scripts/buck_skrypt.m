% 
% %% Buck Converter - Output Voltage
% clear;
% clc;
% close all;
% 
% % Run Simulink model
% simOut = sim('buck');
% 
% % Read voltage data
% vout_data = simOut.get('vout_data');
% 
% % Extract time and voltage
% t = vout_data.Time;
% Vout = vout_data.Data;
% 
% % Plot output voltage 
% figure;
% plot(t, Vout, 'LineWidth', 1.5);
% grid on;
% 
% xlabel('Time [s]');
% ylabel('Output Voltage [V]');
% title('Buck Converter - Output Voltage');
% 
% % Calculate steady-state average
% idx = t >= 0.015;
% 
% Vout_avg = mean(Vout(idx));
% 
% fprintf('Average output voltage: %.4f V\n', Vout_avg);
% 
% %% Inductor Current Analysis
% 
% % Read inductor current data from simulation
% IL_data = simOut.get('IL_data');
% 
% % Extract time and current
% t_IL = IL_data.Time;
% IL = IL_data.Data;
% 
% % Plot inductor current - startup
% figure;
% plot(t_IL, IL, 'LineWidth', 1.5);
% grid on;
% 
% xlabel('Time [s]');
% ylabel('Inductor Current [A]');
% title('Buck Converter - Inductor Current');
% 
% % Calculate average current in steady state
% idx_IL = t_IL >= 0.015;
% 
% IL_avg = mean(IL(idx_IL));
% 
% fprintf('Average inductor current: %.4f A\n', IL_avg);
% 
% %% Inductor Current Ripple - Steady State
% 
% figure;
% plot(t_IL, IL, 'LineWidth', 1.5);
% grid on;
% 
% xlim([0.018 0.0182]);
% 
% xlabel('Time [s]');
% ylabel('Inductor Current [A]');
% title('Buck Converter - Inductor Current Ripple');
% 
% % Calculate peak-to-peak current ripple
% IL_max = max(IL(idx_IL));
% IL_min = min(IL(idx_IL));
% IL_ripple = IL_max - IL_min;
% 
% fprintf('Maximum inductor current: %.4f A\n', IL_max);
% fprintf('Minimum inductor current: %.4f A\n', IL_min);
% fprintf('Inductor current ripple: %.4f A\n', IL_ripple);


%% DC/DC Buck Converter - Simulation Analysis
% MATLAB/Simulink R2025b
% Vin = 24 V, Vout = 12 V, Pout = 60 W

clc;
close all;

%% 1. Run Simulink model

simOut = sim('buck');

% Read simulation data
vout_data = simOut.get('vout_data');
IL_data = simOut.get('IL_data');

% Extract time and signals
tV = vout_data.Time;
Vout = squeeze(vout_data.Data);

tI = IL_data.Time;
IL = squeeze(IL_data.Data);

% Convert to column vectors
tV = tV(:);
Vout = Vout(:);
tI = tI(:);
IL = IL(:);

%% 2. Define steady-state interval

t_start = 0.015;
t_end = 0.020;

idxV = tV >= t_start & tV <= t_end;
idxI = tI >= t_start & tI <= t_end;

% Steady-state values
Vout_avg = mean(Vout(idxV));
Vout_max = max(Vout(idxV));
Vout_min = min(Vout(idxV));
Vout_ripple = Vout_max - Vout_min;

IL_avg = mean(IL(idxI));
IL_max = max(IL(idxI));
IL_min = min(IL(idxI));
IL_ripple = IL_max - IL_min;

%% 3. Display numerical results

fprintf('\n===== BUCK CONVERTER RESULTS =====\n');

fprintf('\nOUTPUT VOLTAGE:\n');
fprintf('Average voltage: %.4f V\n', Vout_avg);
fprintf('Maximum voltage: %.4f V\n', Vout_max);
fprintf('Minimum voltage: %.4f V\n', Vout_min);
fprintf('Voltage ripple: %.4f V\n', Vout_ripple);
fprintf('Voltage ripple: %.2f mV\n', Vout_ripple*1000);

fprintf('\nINDUCTOR CURRENT:\n');
fprintf('Average current: %.4f A\n', IL_avg);
fprintf('Maximum current: %.4f A\n', IL_max);
fprintf('Minimum current: %.4f A\n', IL_min);
fprintf('Current ripple: %.4f A\n', IL_ripple);

%% 4. Create results folder

resultsFolder = 'Results';

if ~exist(resultsFolder, 'dir')
    mkdir(resultsFolder);
end

%% 5. Output voltage - Startup

fig1 = figure('Color', 'w');

plot(tV*1000, Vout, 'LineWidth', 1.5);
grid on;

xlabel('Time [ms]');
ylabel('Output Voltage [V]');
title('Buck Converter - Output Voltage Startup');

exportgraphics(fig1, ...
    fullfile(resultsFolder, 'output_voltage_startup.png'), ...
    'Resolution', 300);

%% 6. Inductor current - Startup

fig2 = figure('Color', 'w');

plot(tI*1000, IL, 'LineWidth', 1.5);
grid on;

xlabel('Time [ms]');
ylabel('Inductor Current [A]');
title('Buck Converter - Inductor Current Startup');

exportgraphics(fig2, ...
    fullfile(resultsFolder, 'inductor_current_startup.png'), ...
    'Resolution', 300);

%% 7. Output voltage ripple

fig3 = figure('Color', 'w');

plot(tV*1000, Vout, 'LineWidth', 1.5);
grid on;

xlim([18 18.2]);

xlabel('Time [ms]');
ylabel('Output Voltage [V]');
title('Buck Converter - Output Voltage Ripple');

exportgraphics(fig3, ...
    fullfile(resultsFolder, 'output_voltage_ripple.png'), ...
    'Resolution', 300);

%% 8. Inductor current ripple

fig4 = figure('Color', 'w');

plot(tI*1000, IL, 'LineWidth', 1.5);
grid on;

xlim([18 18.2]);

xlabel('Time [ms]');
ylabel('Inductor Current [A]');
title('Buck Converter - Inductor Current Ripple');

exportgraphics(fig4, ...
    fullfile(resultsFolder, 'inductor_current_ripple.png'), ...
    'Resolution', 300);

%% 9. Save numerical results

results = table( ...
    Vout_avg, Vout_max, Vout_min, Vout_ripple, ...
    IL_avg, IL_max, IL_min, IL_ripple);

writetable(results, ...
    fullfile(resultsFolder, 'simulation_results.csv'));

disp(' ');
disp('Plots and results saved successfully.');
