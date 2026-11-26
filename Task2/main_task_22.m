%% Final Project: Task 2.2
% Linear Model for population

clear all; close all; clc
addpath(genpath('Sources'))

%% Set Parameters
% Simulation Parameters
simulationParameters = loadSimulationParameter;
 
% Model parameters
a = 0.84;
b = 0.05;  % 1/[mg]
Ts = simulationParameters.Ts; % sampling time [hour]

%% Simulate (Spaghetti Plot Generation)
figure
ax(1) = subplot(211); hold on; grid on;
ax(2) = subplot(212); hold on; grid on;

for i = 1:100
    % Patient definition
    patientName = sprintf('patient#%03d', i);
    patientParameters = loadPatientParameter(patientName);
    
    % Simulate
    sim('simulink_scheme_task2.slx', [0 simulationParameters.T_sim]);
    
    % Dynamically allocate matrices on the first iteration
    if i==1
        ln_INR_all = zeros(length(ln_INR_nonlinear.time), 100);
        dose_all = zeros(length(warfarin_dose.time), 100); 
    end
    
    ln_INR_all(:,i) = ln_INR_nonlinear.signals.values;
    dose_all(:,i) = warfarin_dose.signals.values;
        
    % Visualization inside loop
    stairs(ax(1), ln_INR_linear.time, ln_INR_linear.signals.values, '-k','Linewidth', 1.2);
    stairs(ax(1), ln_INR_nonlinear.time, ln_INR_nonlinear.signals.values, 'Linewidth', 0.8);
end

% Post-Loop Formatting for Spaghetti Plots
% Upper Plot (ln_INR)
plot(ax(1), [ln_INR_linear.time(1) ln_INR_linear.time(end)],[log(2) log(2)],'k-', 'LineWidth', 1)
plot(ax(1), [ln_INR_linear.time(1) ln_INR_linear.time(end)],[log(3) log(3)],'k-', 'LineWidth', 1)

reference = zeros(size(ln_INR_linear.time));
reference(ln_INR_linear.time >= 48) = log(2.5);
stairs(ax(1), ln_INR_linear.time, reference, '--k', 'LineWidth', 1.3)

ylim(ax(1), [0 2])
ylabel(ax(1), 'ln(INR) [dimensionless]')
xlabel(ax(1), 'Time [Hours]')
title(ax(1), 'Population ln(INR) Profiles (Spaghetti Plot)')
grid on

% Lower Plot (Dose)
stairs(ax(2), warfarin_dose.time, warfarin_dose.signals.values, 'Linewidth', 1.2); %same for all patients
ylabel(ax(2), 'Dose [mg]')
xlabel(ax(2), 'Time [Hours]')   
title(ax(2), 'Population Warfarin Dosage')
linkaxes(ax, 'x')

%% Compute mean ln(INR) profile

ln_INR_mean = mean(ln_INR_all, 2);
ln_INR_min  = min(ln_INR_all, [], 2);
ln_INR_max  = max(ln_INR_all, [], 2);
ln_INR_std  = std(ln_INR_all, 0, 2);

dose_mean = mean(dose_all, 2);
dose_min  = min(dose_all, [], 2);
dose_max  = max(dose_all, [], 2);
dose_std  = std(dose_all, 0, 2);

%% Visualization
% ln(INR)
figure
subplot(2,1,1)
hold on
grid on

stairs(ln_INR_linear.time, ln_INR_linear.signals.values, 'r-', 'LineWidth', 1.2)
stairs(ln_INR_nonlinear.time, ln_INR_mean, 'b-', 'LineWidth', 1.2)
stairs([ln_INR_linear.time(1) ln_INR_linear.time(end)], [log(2.5) log(2.5)], '--k')

[t_plot, low_bound] = stairs(ln_INR_nonlinear.time, ln_INR_mean - ln_INR_std);
[~, up_bound] = stairs(ln_INR_nonlinear.time, ln_INR_mean + ln_INR_std);

fill([t_plot; flipud(t_plot)], [low_bound; flipud(up_bound)],'b','FaceAlpha', 0.3);

plot([ln_INR_linear.time(1) ln_INR_linear.time(end)], [log(2) log(2)], 'k')
plot([ln_INR_linear.time(1) ln_INR_linear.time(end)], [log(3) log(3)], 'k')

ylim([0 2])
ylabel('ln(INR) [dimensionless]')
xlabel('Time [Hours]')
legend('Model ln(INR)', 'Mean ln(INR)', 'Reference')
title('Mean \pm 1 std Population INR Profile')

%% Warfarin dose
subplot(2,1,2)
hold on
grid on

[t_plot, low_bound] = stairs(warfarin_dose.time, dose_mean - dose_std);
[~, up_bound] = stairs(warfarin_dose.time, dose_mean + dose_std);
fill([t_plot; flipud(t_plot)], [low_bound; flipud(up_bound)],'b','FaceAlpha', 0.3);
stairs(warfarin_dose.time, dose_mean, 'b', 'LineWidth', 1.2)

ylabel('Dose [mg]')
xlabel('Time [Hours]')
legend('Warfarin Dose')
title('Mean Population Warfarin Dose')
ylim([0 4])