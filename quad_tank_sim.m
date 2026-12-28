% Procede 4 cuves (Johansson) + 2 correcteurs PI - modele non lineaire, MATLAB simple.

clear; clc; close all;

% parametres du procede (point P-, phase minimale)
A   = [28 32 28 32];              % sections des cuves [cm^2]
a   = [0.071 0.057 0.071 0.057];  % trous de sortie   [cm^2]
g   = 981;                        % gravite           [cm/s^2]
k   = [3.33 3.35];                % constantes pompes [cm^3/Vs]
gamma = [0.70 0.60];              % vannes gamma1, gamma2
vmax = 10;                        % tension max pompe [V]

% reglages de simulation
dt = 0.1; Tend = 800; t = 0:dt:Tend; N = length(t);

% consignes (niveaux voulus cuves 1 et 2)
SP1 = 12.4; SP2 = 12.7;

% gains des 2 correcteurs PI
Kp = 3.0; Ki = 0.05;

% memoire
h  = zeros(4, N);   % niveaux h1..h4
v  = zeros(2, N);   % tensions pompes
I1 = 0; I2 = 0;     % integrateurs
h(:,1) = [0;0;0;0];

% boucle principale (Euler)
for n = 1:N-1
    h1=h(1,n); h2=h(2,n); h3=h(3,n); h4=h(4,n);

    % 2 correcteurs PI + saturation + anti-windup
    e1 = SP1 - h1;   e2 = SP2 - h2;
    v1 = Kp*e1 + Ki*I1;
    v2 = Kp*e2 + Ki*I2;
    v1s = min(max(v1,0),vmax);   v2s = min(max(v2,0),vmax);
    if v1s==v1, I1 = I1 + e1*dt; end
    if v2s==v2, I2 = I2 + e2*dt; end
    v(:,n) = [v1s; v2s];

    % modele non lineaire des 4 cuves
    dh1 = -a(1)/A(1)*sqrt(2*g*h1) + a(3)/A(1)*sqrt(2*g*h3) + gamma(1)*k(1)*v1s/A(1);
    dh2 = -a(2)/A(2)*sqrt(2*g*h2) + a(4)/A(2)*sqrt(2*g*h4) + gamma(2)*k(2)*v2s/A(2);
    dh3 = -a(3)/A(3)*sqrt(2*g*h3) + (1-gamma(2))*k(2)*v2s/A(3);
    dh4 = -a(4)/A(4)*sqrt(2*g*h4) + (1-gamma(1))*k(1)*v1s/A(4);

    h(:,n+1) = max(h(:,n) + [dh1;dh2;dh3;dh4]*dt, 0);
end
v(:,N) = v(:,N-1);

% trace des niveaux
figure('Name','Quadruple-Tank + PI control','Position',[200 150 900 600]);
subplot(2,1,1); hold on; grid on;
plot(t, h(1,:), 'b', 'LineWidth',1.5);
plot(t, h(2,:), 'r', 'LineWidth',1.5);
plot(t, h(3,:), 'c--','LineWidth',1.0);
plot(t, h(4,:), 'm--','LineWidth',1.0);
yline(SP1,'b:'); yline(SP2,'r:');
xlabel('Time [s]'); ylabel('Level [cm]');
title('Niveaux des cuves  (h1, h2 regulees ; h3, h4 cuves hautes)');
legend('h1','h2','h3','h4','Location','best');

% trace des commandes
subplot(2,1,2); hold on; grid on;
plot(t, v(1,:), 'b','LineWidth',1.5);
plot(t, v(2,:), 'r','LineWidth',1.5);
xlabel('Time [s]'); ylabel('Pump voltage [V]');
title('Signaux de commande (Pompe 1, Pompe 2)');
legend('v1','v2','Location','best');
