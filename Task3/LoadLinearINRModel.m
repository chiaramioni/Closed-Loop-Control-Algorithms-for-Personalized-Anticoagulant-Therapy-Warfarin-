function SystemModel = LoadLinearINRModel()

    % Discrete Linear Model
    A = 0.84;
    B = 0.05;
    C = 1;
    D = 0;

    % Structure 
    SystemModel.A = A;
    SystemModel.B = B;
    SystemModel.C = C;
    SystemModel.D = D;
    SystemModel.M = 0;

end