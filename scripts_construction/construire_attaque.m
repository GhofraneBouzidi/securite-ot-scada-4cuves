% Construit un petit modele Simulink "attaque_zda" qui montre l'attaque a dynamique nulle.
% Run -> ScopeX : h1,h2 plats (invisible), h3,h4 derivent.

clear; clc;

% matrices du modele au point P+ (pour les blocs)
T=[63.2 91.4 39.0 56.1]; A1=28;A2=32;A3=28;A4=32;
A=[-1/T(1) 0 A3/(A1*T(3)) 0; 0 -1/T(2) 0 A4/(A2*T(4));
    0 0 -1/T(3) 0; 0 0 0 -1/T(4)];
k1=3.14;k2=3.29;g1=0.43;g2=0.34;
B=[g1*k1/A1 0; 0 g2*k2/A2; 0 (1-g2)*k2/A3; (1-g1)*k1/A4 0];
v=[0;0;-1;0.9716];              % condition initiale = direction d'attaque
assignin('base','A',A); assignin('base','B',B); assignin('base','v',v);

mdl='attaque_zda';
if bdIsLoaded(mdl), close_system(mdl,0); end
new_system(mdl); open_system(mdl);
add=@(lib,name,pos) add_block(lib,[mdl '/' name],'Position',pos);

% generateur d'attaque  a(t) = w*exp(z0*t)
add('simulink/Sources/Clock','Clock',[30 100 60 130]);
add('simulink/Math Operations/Gain','Gz0',[100 100 140 130]);
set_param([mdl '/Gz0'],'Gain','0.012783');
add('simulink/Math Operations/Math Function','Exp',[180 100 220 130]);
set_param([mdl '/Exp'],'Function','exp');
add('simulink/Math Operations/Gain','Gw',[260 95 300 135]);
set_param([mdl '/Gw'],'Gain','[0.5316;-0.4953]','Multiplication','Matrix(K*u)');

% procede lineaire (sortie = les 4 etats)
add('simulink/Continuous/State-Space','Sys',[360 80 460 150]);
set_param([mdl '/Sys'],'A','A','B','B','C','eye(4)','D','zeros(4,2)','X0','v');

% scope
add('simulink/Sinks/Scope','ScopeX',[540 95 580 135]);

% cablage
L=@(s,d) add_line(mdl,s,d,'autorouting','on');
L('Clock/1','Gz0/1'); L('Gz0/1','Exp/1'); L('Exp/1','Gw/1'); L('Gw/1','Sys/1');
L('Sys/1','ScopeX/1');

set_param(mdl,'Solver','ode45','StopTime','300');
save_system(mdl);
disp('Modele "attaque_zda" cree. Run -> ScopeX : h1,h2 a 0, h3,h4 derivent.');
