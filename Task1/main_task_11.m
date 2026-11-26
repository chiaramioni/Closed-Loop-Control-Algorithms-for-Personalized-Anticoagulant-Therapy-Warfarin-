%% Final Project: Task 1.1
% PID control of patient#001

clear all; close all; clc
addpath(genpath('Sources'))

%% Parameters
simulationParameters=loadSimulationParameter;

% patient#001
patientParameters=loadPatientParameter('patient#001');        

%% Simulate 
Kp = 10;   % proportional gain [mg]                       
Ki = 0.05; % integral gain [mg/hour]             
Kd = 10;   % derivative gain [mg*hour] 
Ts = simulationParameters.Ts; % sampling time [hour]

sim('simulink_scheme_task1.slx', [0, simulationParameters.T_sim]);
    
%% Visualization
figure   

% Plant Output: INR
ax(1) = subplot(211);
hold on 
h(1) = stairs(INR_r.time, INR_r.signals.values, '--k','Linewidth', 1.5);
h(2) = stairs(INR.time, INR.signals.values, 'Linewidth', 1);
plot([INR.time(1) INR.time(end)],[2 2],'k-')
plot([INR.time(1) INR.time(end)],[3 3],'k-')
ylim([0.5 4])
legend(h, {'Reference INR','measured INR'},'Location','SE')
ylabel('INR [dimensionless]')
xlabel('Time [Hours]')
title('Patient #001 INR profile')
grid on 

% Contorl Input: Warfarin
ax(2) = subplot(212); 
stairs( warfarin_dose.time, warfarin_dose.signals.values, 'Linewidth', 1.5);
ylabel('Dose [mg]')
xlabel('Time [Hours]')   
legend('Warfarin Dose','Location','NE')
grid on 
title('Patient #001 Dose')
linkaxes(ax, 'x')