%% ============================================================
%  ajouter_protection.m
%  Ajoute la ZONE PROTECTION (Moving Target Defense) dans projet_complet.
%  A lancer APRES ajouter_securite.m (reutilise le generateur d'attaque "Gw").
%  Montre : avec gamma change, l'attaque redevient VISIBLE sur la sortie.
%  !! NE PAS mettre "clear" ici : ça effacerait B, v, Caug... du workspace.
%% ============================================================
mdl = 'projet_complet';
if ~bdIsLoaded(mdl)
    error('Ouvre d''abord "projet_complet", puis relance.');
end

% matrices (dans l'espace de travail, pour les blocs)
T=[63.2 91.4 39.0 56.1]; A1=28;A2=32;A3=28;A4=32;
A=[-1/T(1) 0 A3/(A1*T(3)) 0; 0 -1/T(2) 0 A4/(A2*T(4)); 0 0 -1/T(3) 0; 0 0 0 -1/T(4)];
k1=3.14; k2=3.29;
Bmtd=[0.50*k1/A1 0; 0 0.41*k2/A2; 0 (1-0.41)*k2/A3; (1-0.50)*k1/A4 0]; % gamma change
v=[0;0;-1;0.9716];
assignin('base','A',A); assignin('base','Bmtd',Bmtd); assignin('base','v',v);

% nettoie si deja present
for nm={'SysMTD','ScopeMTD','ZONE_PROTECTION'}
    if ~isempty(find_system(mdl,'SearchDepth',1,'Name',nm{1})), delete_block([mdl '/' nm{1}]); end
end

add_block('built-in/Note',[mdl '/ZONE_PROTECTION'],'Position',[60 840], ...
    'Text','=== ZONE PROTECTION (MTD : gamma change -> attaque VISIBLE) ===');

add_block('simulink/Continuous/State-Space',[mdl '/SysMTD'],'Position',[390 880 500 950]);
set_param([mdl '/SysMTD'],'A','A','B','Bmtd','C','[1 0 0 0;0 1 0 0]','D','zeros(2,2)','X0','v');
add_block('simulink/Sinks/Scope',[mdl '/ScopeMTD'],'Position',[560 895 600 935]);

% relie le generateur d'attaque existant (Gw) a la zone protection
add_line(mdl,'Gw/1','SysMTD/1','autorouting','on');
add_line(mdl,'SysMTD/1','ScopeMTD/1','autorouting','on');

save_system(mdl);
disp('Zone PROTECTION (MTD) ajoutee.');
disp('ScopeMTD : la sortie REAGIT (attaque visible) alors que ScopeAtt restait plat.');
disp('Rappel : la Protection structurelle (capteur h3) est deja dans SysObs.');
