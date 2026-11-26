%% Final Project: Task 2
% Model implementation patient#001

clear all; close all; clc
addpath(genpath('Sources'))

%% Set Parameters
% Simulation Parameters
simulationParameters=loadSimulationParameter;   

% Select one patient: patient#001, patient#002, ..., patient#100    
patientParameters=loadPatientParameter('patient#001');        

%% Simulate 
% Model parameters
a = 0.84;
b = 0.05;  % 1/[mg]
Ts = simulationParameters.Ts; % sampling time [hour]

sim('simulink_scheme_task2.slx', [0, simulationParameters.T_sim]);

%% Visualization
figure   

% Plant Output: ln(INR)
ax(1) = subplot(211);
hold on 
h(1) = stairs(ln_INR_linear.time, ln_INR_linear.signals.values,'r-','Linewidth', 1);
h(2) = stairs(ln_INR_nonlinear.time, ln_INR_nonlinear.signals.values,'b-', 'Linewidth', 1);

reference = log(1)*ones(size(ln_INR_linear.time));
reference(ln_INR_linear.time >= 48) = log(2.5);
h(3) = stairs(ln_INR_linear.time, reference,'--k', 'LineWidth', 1);
plot([ln_INR_linear.time(1) ln_INR_linear.time(end)],[log(2) log(2)],'k-')
plot([ln_INR_nonlinear.time(1) ln_INR_nonlinear.time(end)],[log(3) log(3)],'k-')
ylim([0 2])
legend(h, {'Model ln(INR)','True ln(INR)','Reference ln(INR)'},'Location','SE')
ylabel('ln(INR) [dimensionless]')
xlabel('Time [Hours]')
title('Patient #001 INR profile')
grid on 

% Contorl Input: Warfarin
ax(2) = subplot(212); 
stairs( warfarin_dose.time, warfarin_dose.signals.values, 'Linewidth', 1);
ylabel('Dose [mg]')
xlabel('Time [Hours]')   
legend('Warfarin Dose','Location','NE')
grid on 
title('Patient #001 Dose')
linkaxes(ax, 'x')


