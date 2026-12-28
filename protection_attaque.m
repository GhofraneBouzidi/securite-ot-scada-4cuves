% Deux protections contre l'attaque a dynamique nulle (procede 4 cuves).
% P1 : structurelle (ajout capteur h3).   P2 : Moving Target Defense (gamma change).

clear; clc; close all;

T=[63.2 91.4 39.0 56.1]; A1=28;A2=32;A3=28;A4=32;
A=[-1/T(1) 0 A3/(A1*T(3)) 0; 0 -1/T(2) 0 A4/(A2*T(4)); 0 0 -1/T(3) 0; 0 0 0 -1/T(4)];
k1=3.14;k2=3.29;
Bof=@(g1,g2)[g1*k1/A1 0; 0 g2*k2/A2; 0 (1-g2)*k2/A3; (1-g1)*k1/A4 0];
B=Bof(0.43,0.34);
z0=0.012783; v=[0;0;-1;0.9716]; w=[0.5316;-0.4953];
C2=[1 0 0 0;0 1 0 0]; C3=[1 0 0 0;0 1 0 0;0 0 1 0];

% Protection 1 : sigma_min de R(z) ; =0 => zero invariant existe
zr=linspace(-0.09,0.04,400); s2=zeros(size(zr)); s3=zeros(size(zr));
for i=1:numel(zr)
    R2=[zr(i)*eye(4)-A -B; C2 zeros(2,2)]; s2(i)=min(svd(R2));
    R3=[zr(i)*eye(4)-A -B; C3 zeros(3,2)]; s3(i)=min(svd(R3));
end
fprintf('min sigma 2 capteurs = %.4f (touche 0 -> zero existe)\n',min(s2));
fprintf('min sigma +capteur h3= %.4f (reste >0 -> AUCUN zero)\n',min(s3));

figure('Position',[150 400 760 380]); hold on; grid on;
plot(zr,s2,'r','LineWidth',2); plot(zr,s3,'g','LineWidth',2);
xline(0,'k'); plot(z0,0,'ro','MarkerFaceColor','r');
text(z0,0.02,'zero instable z=+0.0128','Color','r','FontSize',8);
xlabel('z'); ylabel('\sigma_{min}(R(z))');
title('Protection 1 : +capteur h3 -> plus de zero instable (attaque impossible)');
legend('2 capteurs (h1,h2)','+ capteur h3','Location','north');

% Protection 2 : Moving Target Defense (comparaison sans defense / gamma change)
dt=0.5; Tend=300; t=0:dt:Tend; N=numel(t);
simy=@(Br) run_sim(A,Br,C2,v,w,z0,dt,N);
rn_nom=simy(B);             % sans defense : attaque furtive
rn_mtd=simy(Bof(0.50,0.41));% MTD : gamma a change
thr=0.5; idx=find(rn_mtd>thr,1);
fprintf('Max|y| sans defense=%.2f | avec MTD=%.2f | alarme t=%.0f s\n',max(rn_nom),max(rn_mtd),t(idx));

figure('Position',[150 400 760 380]); hold on; grid on;
plot(t,rn_nom,'b','LineWidth',2); plot(t,rn_mtd,'g','LineWidth',2);
yline(thr,'r--'); xline(t(idx),'k:');
xlabel('Temps [s]'); ylabel('|sortie mesuree|');
title(sprintf('Protection 2 : Moving Target Defense -> alarme a t=%.0f s',t(idx)));
legend('sans defense (invisible)','avec MTD (revelee)','seuil','Location','northwest');

% fonction locale : norme de la sortie sous attaque
function rn=run_sim(A,Br,C,v,w,z0,dt,N)
    dx=v; rn=zeros(N,1);
    for i=1:N
        y=C*dx; rn(i)=norm(y);
        dx=dx+dt*(A*dx+Br*(w*exp(z0*(i-1)*dt)));
    end
end
