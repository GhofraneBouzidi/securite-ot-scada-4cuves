function animation_projet3

% --- parametres (attaque, temps des phases, niveaux initiaux) ---
z0=0.012783; v=[0;0;-1;0.9716];
h0=[12.6;13.0;4.8;4.9]; Hmax=25; seuil=3;
t_att=45; t_prot=120; t_prot2=185; Tend=250; dt=0.6; tv=0:dt:Tend; Nf=numel(tv);
decay=0.05; dxp = v*exp(z0*(t_prot-t_att));
w=1.4;
Tk=[1.5 2.4 2.2; 7.1 2.4 2.2; 1.5 5.9 1.9; 7.1 5.9 1.9];

% --- fenetre + reservoir ---
f=figure('Name','Procede 4 cuves (schema propre)','Color',[0.10 0.11 0.15],'Position',[80 50 1200 710]);
ax=axes('Parent',f,'Position',[0.02 0.15 0.66 0.82]); hold(ax,'on');
axis(ax,[0 10 0 10]); axis(ax,'off');
rectangle('Parent',ax,'Position',[0.5 0.2 9 0.75],'FaceColor',[0.10 0.33 0.58],'EdgeColor','w','LineWidth',1.2);
text(ax,5,0.57,'Reservoir','Color','w','HorizontalAlignment','center','FontSize',9);

% --- tuyaux croises (P1->cuves 1&4, P2->cuves 2&3) ---
pipes={ [4.5 1.77;4.5 2.3;4.5 5.0;2.0 5.0;2.0 4.6];
        [4.5 2.3;4.5 8.7;7.8 8.7;7.8 7.8];
        [5.5 1.77;5.5 2.3;5.5 5.0;8.0 5.0;8.0 4.6];
        [5.5 2.3;5.5 9.1;2.2 9.1;2.2 7.8];
        [2.4 5.9;2.4 4.6]; [7.6 5.9;7.6 4.6];
        [2.2 2.4;2.2 0.95]; [7.8 2.4;7.8 0.95] };
for i=1:numel(pipes), P=pipes{i}; plot(ax,P(:,1),P(:,2),'Color',[0.45 0.45 0.5],'LineWidth',3); end
plot(ax,[4.5 4.5],[0.95 1.13],'Color',[0.45 0.45 0.5],'LineWidth',3);
plot(ax,[5.5 5.5],[0.95 1.13],'Color',[0.45 0.45 0.5],'LineWidth',3);
text(ax,6.6,8.95,'P1 \rightarrow Cuve 4','Color',[0.7 0.8 1],'FontSize',8);
text(ax,3.4,9.35,'P2 \rightarrow Cuve 3','Color',[0.7 0.8 1],'FontSize',8);

% --- vannes gamma1 / gamma2 ---
for xv=[4.5 5.5], rectangle('Parent',ax,'Position',[xv-0.14 2.16 0.28 0.28],'FaceColor',[1 0.85 0.2],'EdgeColor','k'); end
text(ax,4.05,2.3,'\gamma_1','Color','w','FontSize',11); text(ax,5.9,2.3,'\gamma_2','Color','w','FontSize',11);

% --- les 4 cuves (contour + niveau d'eau + etiquette) ---
nm={'Cuve 1','Cuve 2','Cuve 3','Cuve 4'};
for i=1:4
    x=Tk(i,1); yb=Tk(i,2); Hd=Tk(i,3);
    plot(ax,[x x],[yb yb+Hd],'w','LineWidth',2.5); plot(ax,[x+w x+w],[yb yb+Hd],'w','LineWidth',2.5);
    plot(ax,[x x+w],[yb yb],'w','LineWidth',2.5);
    Wt(i)=rectangle('Parent',ax,'Position',[x yb w 0.01],'FaceColor',[0.15 0.55 1],'EdgeColor','none');
    text(ax,x+w/2,yb+Hd-0.25,nm{i},'Color','w','HorizontalAlignment','center','FontSize',8,'FontWeight','bold');
    Lv(i)=text(ax,x+w/2,yb+Hd*0.45,'','Color',[1 1 1],'HorizontalAlignment','center','FontWeight','bold','FontSize',11);
end

% --- les 2 pompes ---
P1=rectangle('Parent',ax,'Position',[4.5-0.32 1.13 0.64 0.64],'Curvature',[1 1],'FaceColor',[0.2 0.8 0.3],'EdgeColor','w','LineWidth',1.5);
P2=rectangle('Parent',ax,'Position',[5.5-0.32 1.13 0.64 0.64],'Curvature',[1 1],'FaceColor',[0.2 0.8 0.3],'EdgeColor','w','LineWidth',1.5);
text(ax,4.5,0.95,'Pompe 1','Color',[0.8 1 0.8],'HorizontalAlignment','center','FontSize',8);
text(ax,5.5,0.95,'Pompe 2','Color',[0.8 1 0.8],'HorizontalAlignment','center','FontSize',8);

% --- capteurs (h1, h2 verts ; h3 ajoute en jaune) ---
stub=@(x1,y1,x2,y2) plot(ax,[x1 x2],[y1 y2],'Color',[0.7 0.7 0.7],'LineWidth',1);
Cs(1)=rectangle('Parent',ax,'Position',[0.85 3.1 0.4 0.4],'Curvature',[.3 .3],'FaceColor',[0.2 0.8 0.3],'EdgeColor','w'); stub(1.25,3.3,1.5,3.3);
text(ax,1.05,2.85,'capteur h_1','Color',[0.7 1 0.7],'FontSize',8,'HorizontalAlignment','center');
Cs(2)=rectangle('Parent',ax,'Position',[8.75 3.1 0.4 0.4],'Curvature',[.3 .3],'FaceColor',[0.2 0.8 0.3],'EdgeColor','w'); stub(8.5,3.3,8.75,3.3);
text(ax,8.95,2.85,'capteur h_2','Color',[0.7 1 0.7],'FontSize',8,'HorizontalAlignment','center');
Cs(3)=rectangle('Parent',ax,'Position',[0.85 6.5 0.4 0.4],'Curvature',[.3 .3],'FaceColor',[1 0.85 0.2],'EdgeColor','w'); stub(1.25,6.7,1.5,6.7);
text(ax,1.1,6.25,'capteur AJOUTE h_3','Color',[1 0.9 0.4],'FontSize',7,'HorizontalAlignment','center');

% --- titre d'attaque + gouttes d'eau animees ---
Atk=text(ax,5,9.7,'','Color',[1 0.3 0.3],'HorizontalAlignment','center','FontSize',12,'FontWeight','bold');
pf=[1 2 3 4 5 6]; Ndrop=2; drops=cell(numel(pf),1);
for ii=1:numel(pf)
    for j=1:Ndrop, drops{ii}(j)=plot(ax,NaN,NaN,'o','MarkerSize',5,'MarkerFaceColor',[0.3 0.7 1],'MarkerEdgeColor','none'); end
end

% --- panneau droit : courbe de tendance + ecran SCADA + etats ---
axT=axes('Parent',f,'Position',[0.72 0.55 0.26 0.40]); hold(axT,'on'); grid(axT,'on');
set(axT,'Color',[0.16 0.16 0.2],'XColor','w','YColor','w');
l1=animatedline(axT,'Color',[0.2 0.6 1],'LineWidth',2); l2=animatedline(axT,'Color',[0.1 0.4 1],'LineWidth',2);
l3=animatedline(axT,'Color',[1 0.6 0.2],'LineWidth',2,'LineStyle','--'); l4=animatedline(axT,'Color',[1 0.3 0.2],'LineWidth',2,'LineStyle','--');
axis(axT,[0 Tend 0 Hmax]); title(axT,'Tendance','Color','w'); legend(axT,{'h1','h2','h3','h4'},'TextColor','w','FontSize',7,'Location','northwest');
tScada=uicontrol('Style','text','Units','normalized','Position',[0.72 0.42 0.26 0.10],'BackgroundColor',[0.08 0.3 0.5],'ForegroundColor','w','FontSize',12,'FontWeight','bold','HorizontalAlignment','left','String','');
tDet=uicontrol('Style','text','Units','normalized','Position',[0.72 0.36 0.26 0.05],'BackgroundColor',[0.2 0.6 0.2],'ForegroundColor','w','FontSize',12,'FontWeight','bold','String','DETECTEUR : OK');
tProt=uicontrol('Style','text','Units','normalized','Position',[0.72 0.30 0.26 0.05],'BackgroundColor',[0.3 0.3 0.3],'ForegroundColor','w','FontSize',12,'FontWeight','bold','String','PROTECTION : inactive');
tNarr=uicontrol('Style','text','Units','normalized','Position',[0.02 0.02 0.96 0.09],'BackgroundColor',[0.10 0.11 0.15],'ForegroundColor',[1 0.9 0.3],'FontSize',13,'FontWeight','bold','String','');

% --- boucle principale : calcule les niveaux et met a jour l'affichage ---
phase=0;
for k=1:Nf
    t=tv(k);
    % niveaux selon la phase : normal / attaque / protection (retour a la normale)
    if t<t_att
        dx=zeros(4,1);
    elseif t<t_prot
        dx=v*exp(z0*(t-t_att));
    else
        dx=dxp*exp(-decay*(t-t_prot));
    end
    h=h0+dx; hd=min(max(h,0),Hmax);
    for i=1:4
        set(Wt(i),'Position',[Tk(i,1) Tk(i,2) w max(hd(i)/Hmax*Tk(i,3),0.001)]);
        set(Lv(i),'String',sprintf('%.1f',h(i)));
    end
    addpoints(l1,t,min(h(1),Hmax)); addpoints(l2,t,min(h(2),Hmax));
    addpoints(l3,t,min(max(h(3),0),Hmax)); addpoints(l4,t,min(h(4),Hmax));
    % gouttes qui circulent dans les tuyaux
    phase=phase+0.05;
    for ii=1:numel(pf)
        P=pipes{pf(ii)};
        for j=1:Ndrop, s=mod(phase+(j-1)/Ndrop,1); p=pathpt(P,s); set(drops{ii}(j),'XData',p(1),'YData',p(2)); end
    end
    cp=[0.2 0.8 0.3]*(0.7+0.3*mod(k,2)); set(P1,'FaceColor',cp); set(P2,'FaceColor',cp);
    set(tScada,'String',sprintf('ECRAN SCADA\n  Cuve 1 : %.1f cm\n  Cuve 2 : %.1f cm',h(1),h(2)));

    % detecteur : alarme si h3/h4 derivent
    attaque_active = (t>=t_att) && (t<t_prot);
    if abs(dx(3))>seuil || abs(dx(4))>seuil
        set(tDet,'String','DETECTEUR : ALARME !','BackgroundColor',[0.9 0.2 0.2]); set(Cs(3),'FaceColor',[1 0.2 0.2]);
    else
        set(tDet,'String','DETECTEUR : OK','BackgroundColor',[0.2 0.6 0.2]); set(Cs(3),'FaceColor',[1 0.85 0.2]);
    end

    % textes de narration selon la phase
    if t<t_att
        set(Atk,'String','','Color',[1 0.3 0.3]); set(P1,'EdgeColor','w'); set(P2,'EdgeColor','w');
        set(tProt,'String','PROTECTION : inactive','BackgroundColor',[0.3 0.3 0.3]);
        set(tNarr,'String','FONCTIONNEMENT NORMAL : P1 alimente Cuve 1 et Cuve 4 ; P2 alimente Cuve 2 et Cuve 3.');
    elseif attaque_active && abs(dx(3))<=seuil && abs(dx(4))<=seuil
        set(Atk,'String','ATTAQUANT : injection a(t) sur les pompes','Color',[1 0.3 0.3]); set(P1,'EdgeColor',[1 0.3 0.3]); set(P2,'EdgeColor',[1 0.3 0.3]);
        set(tProt,'String','PROTECTION : inactive','BackgroundColor',[0.3 0.3 0.3]);
        set(tNarr,'String','ATTAQUE : l''ecran SCADA (h1,h2) ne bouge pas -> INVISIBLE pour l''operateur...');
    elseif attaque_active
        set(Atk,'String','ATTAQUANT : injection a(t) sur les pompes','Color',[1 0.3 0.3]); set(P1,'EdgeColor',[1 0.3 0.3]); set(P2,'EdgeColor',[1 0.3 0.3]);
        set(tProt,'String','PROTECTION : inactive','BackgroundColor',[0.3 0.3 0.3]);
        set(tNarr,'String','DETECTION : h3/h4 (cachees) derivent -> le capteur ajoute + observateur LEVE L''ALARME.');
    elseif t<t_prot2
        set(Atk,'String','PROTECTION 1 : capteur h3 ajoute','Color',[0.3 1 0.4]); set(P1,'EdgeColor','w'); set(P2,'EdgeColor','w');
        set(tProt,'String','PROTECTION 1 : capteur h3 (structurelle)','BackgroundColor',[0.15 0.55 0.9]);
        set(Cs(3),'FaceColor',[0.2 0.8 0.3]);
        set(tNarr,'String','PROTECTION 1 (structurelle) : le capteur h3 ajoute supprime le zero instable -> l''attaque a dynamique nulle devient IMPOSSIBLE.');
    else
        set(Atk,'String','PROTECTION 2 : MTD (gamma change)','Color',[0.3 1 0.4]); set(P1,'EdgeColor','w'); set(P2,'EdgeColor','w');
        set(tProt,'String','PROTECTION 2 : MTD (gamma change)','BackgroundColor',[0.55 0.35 0.9]);
        set(Cs(1),'FaceColor',[1 0.85 0.2]); set(Cs(2),'FaceColor',[1 0.85 0.2]);
        set(tNarr,'String','PROTECTION 2 (MTD) : on change gamma periodiquement -> l''attaque pre-calculee ne colle plus -> elle devient VISIBLE et inoffensive.');
    end
    drawnow; pause(0.03);
end
end

% --- sous-fonction : position d'une goutte le long d'un tuyau ---
function xy=pathpt(P,s)
    d=sqrt(sum(diff(P).^2,2)); cum=[0;cumsum(d)]; Lt=cum(end);
    if Lt==0, xy=P(1,:); return; end
    tg=s*Lt; seg=find(cum<=tg,1,'last'); if seg>=size(P,1), seg=size(P,1)-1; end
    r=(tg-cum(seg))/max(d(seg),eps); xy=P(seg,:)+r*(P(seg+1,:)-P(seg,:));
end
