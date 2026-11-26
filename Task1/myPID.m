%% myPID
% r: reference
% y: measured signal
% Kp: proportional constant
% Ki: integral constant
% Kd: derivative constant

function out = myPID(r,y,integral_old,error_old,Kp,Ki,Kd,T_sample)
    % Current error
    e = r-y;
    % Proportional action
    P = Kp*e;
    % Derivative action
    de = (e-error_old)/T_sample;
    D = Kd*de;
    % Integral action
    integral = integral_old + (e * T_sample);
    I = Ki * integral;

    u = P+I+D; % final action
    error = e; % current error

    % Final output
    out = [u, integral, error];
end

