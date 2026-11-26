%% Final Project: Task 1.2
% PID control for population

clear all; close all; clc
addpath(genpath('Sources'))

%% Set Parameters
% Simulation Parameters
simulationParameters = loadSimulationParameter;

Kp = 10;   % proportional gain [mg]                       
Ki = 0.05; % integral gain [mg/hour]             
Kd = 10;   % derivative gain [mg*hour] 
Ts = simulationParameters.Ts; % sampling time [hour]

%% Simulate (Spaghetti Plot Generation)
figure;
ax(1) = subplot(211); hold on; grid on;
ax(2) = subplot(212); hold on; grid on;

for i = 1:100
    % Patient definition
    patientName = sprintf('patient#%03d', i);
    patientParameters = loadPatientParameter(patientName);
    
    % Simulate
    sim('simulink_scheme_task1.slx', [0 simulationParameters.T_sim]);
    
    % Dynamically allocate matrices on the first iteration
    if i==1
        INR_all = zeros(length(INR.time), 100);
        dose_all = zeros(length(warfarin_dose.time), 100);
    end
    
    INR_all(:,i) = INR.signals.values;
    dose_all(:,i) = warfarin_dose.signals.values;
    
    % Visualization inside loop
    stairs(ax(1), INR.time, INR.signals.values, 'Linewidth', 0.8);
    stairs(ax(2), warfarin_dose.time, warfarin_dose.signals.values, 'Linewidth', 0.8);
end

% Post-Loop Formatting for Spaghetti Plots
% Upper Plot (INR)
stairs(ax(1), INR_r.time, INR_r.signals.values, '--k', 'Linewidth', 1.3);
plot(ax(1), [INR.time(1) INR.time(end)], [2 2], 'k-', 'LineWidth', 1)
plot(ax(1), [INR.time(1) INR.time(end)], [3 3], 'k-', 'LineWidth', 1)
ylim(ax(1), [0.5 5])
ylabel(ax(1), 'INR [dimensionless]')
xlabel(ax(1), 'Time [Hours]')
title(ax(1), 'Population INR Profiles (Spaghetti Plot)')

% Lower Plot (Dose)
ylabel(ax(2), 'Dose [mg]')
xlabel(ax(2), 'Time [Hours]')   
title(ax(2), 'Population Warfarin Dose')
linkaxes(ax, 'x')

%% Compute mean INR profile

INR_mean = mean(INR_all, 2);
INR_min  = min(INR_all, [], 2);
INR_max  = max(INR_all, [], 2);
INR_std  = std(INR_all, 0, 2);

dose_mean = mean(dose_all, 2);
dose_min  = min(dose_all, [], 2);
dose_max  = max(dose_all, [], 2);
dose_std  = std(dose_all, 0, 2);

%% Visualization
%INR
figure
subplot(2,1,1)
hold on
grid on

stairs(INR.time, INR_mean, 'b', 'LineWidth', 1.5)
stairs(INR_r.time, INR_r.signals.values, '--k', 'LineWidth', 1.5)

[t_plot, low_bound] = stairs(INR.time, INR_mean - INR_std);
[~, up_bound] = stairs(INR.time, INR_mean + INR_std);

fill([t_plot; flipud(t_plot)], [low_bound; flipud(up_bound)],'b','FaceAlpha', 0.3);

plot([INR.time(1) INR.time(end)], [2 2], 'k')
plot([INR.time(1) INR.time(end)], [3 3], 'k')

ylim([0.5 4])
ylabel('INR [dimensionless]')
xlabel('Time [Hours]')
legend('mean INR', 'Reference INR')
title('Mean \pm 1 std Population INR Profile')

%% Warfarin dose
subplot(2,1,2)
hold on
grid on

[t_plot, low_bound] = stairs(warfarin_dose.time, dose_mean - dose_std);
[~, up_bound] = stairs(warfarin_dose.time, dose_mean + dose_std);
fill([t_plot; flipud(t_plot)], [low_bound; flipud(up_bound)],'b','FaceAlpha', 0.3);
stairs(warfarin_dose.time, dose_mean, 'b', 'LineWidth', 1.5)

ylabel('Dose [mg]')
xlabel('Time [Hours]')
legend('Warfarin Dose')
title('Mean Population Warfarin Dose')
ylim([0, 20])