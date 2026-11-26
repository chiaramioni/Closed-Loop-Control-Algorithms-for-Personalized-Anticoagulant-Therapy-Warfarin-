function out = myLinearModel(u,x,a,b)

    % Linear model
    x_next = a*x + b*u;
    
    % Final output
    out = x_next;
