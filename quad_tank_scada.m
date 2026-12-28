function quad_tank_scada
%% ============================================================
%  QUADRUPLE-TANK  -  INTERACTIVE HYBRID SCADA / HMI
%  Real-time supervision screen (NOT a replay animation).
%  The operator changes setpoints, valves and gains LIVE, with
%  the sliders, WITHOUT editing the code.
%
%  "Hybrid" = continuous tank dynamics + discrete PLC logic
%             (alarms, pump saturation, operating modes).
%
%  How to use:  run the file, press DEMARRER, then move the sliders.
%% ============================================================

% ---------------- Process parameters (fixed) ----------------
P.A    = [28 32 28 32];              % tank cross-sections [cm^2]
P.a    = [0.071 0.057 0.071 0.057];  % outlet holes        [cm^2]
P.g    = 981;                        % gravity             [cm/s^2]
P.k    = [3.33 3.35];                % pump constants      [cm^3/Vs]
P.vmax = 10;                         % max pump voltage    [V]
P.hmax = 25;                         % tank capacity (draw + alarms) [cm]
P.dt   = 0.1;                        % simulation step     [s]
P.sub  = 4;                          % sub-steps per timer tick (speed)

% ---------------- Operator settings (LIVE, editable) --------
S.SP    = [12.4;12.7];   % setpoints (desired levels)  [cm]
S.gamma = [0.70;0.60];   % valve ratios gamma1,gamma2
S.Kp    = 3.0;           % PI proportional gain
S.Ki    = 0.05;          % PI integral gain
S.HH    = 20;            % high alarm level [cm]
S.LL    = 2;             % low  alarm level [cm]

% ---------------- Simulation state --------------------------
S.h = [0;0;0;0];  S.I = [0;0];  S.v = [0;0];  S.time = 0;  S.running = false;

% ---------------- Drawing geometry of the 4 tanks -----------
G.x0   = [2.2 6.4 2.2 6.4];   % left x of each tank (tanks 1,2,3,4)
G.base = [1.2 1.2 6.0 6.0];   % bottom y of each tank
G.Hd   = [3.5 3.5 2.8 2.8];   % drawn height (represents 0..hmax)
G.w    = 1.4;                 % tank width

%% ======================= BUILD THE HMI =====================
H.fig = figure('Name','SCADA - Quadruple Tank (hybrid, interactive)', ...
    'NumberTitle','off','Position',[120 90 1180 680], ...
    'Color',[0.93 0.93 0.95],'Resize','off','MenuBar','none', ...
    'CloseRequestFcn',@onClose);

uicontrol('Style','text','Units','pixels','Position',[20 650 1140 24], ...
    'String','SCADA - Procede a quatre cuves  (supervision temps reel, parametres modifiables en direct)', ...
    'FontSize',12,'FontWeight','bold','BackgroundColor',[0.93 0.93 0.95]);

% ---------- Mimic axes (the 4-tank synoptic) ----------
H.axM = axes('Parent',H.fig,'Units','pixels','Position',[40 210 380 430]);
hold(H.axM,'on'); axis(H.axM,[0 10 0 10]);
set(H.axM,'Color',[0.10 0.12 0.18],'XTick',[],'YTick',[],'Box','on');
title(H.axM,'Synoptique','Color','k');
names = {'Cuve 1','Cuve 2','Cuve 3','Cuve 4'};
for i=1:4
    x0=G.x0(i); yb=G.base(i); Hd=G.Hd(i);
    % tank walls
    line(H.axM,[x0 x0],[yb yb+Hd],'Color','w','LineWidth',2);
    line(H.axM,[x0+G.w x0+G.w],[yb yb+Hd],'Color','w','LineWidth',2);
    line(H.axM,[x0 x0+G.w],[yb yb],'Color','w','LineWidth',2);
    % water fill (updated live)
    H.water(i)=rectangle('Parent',H.axM,'Position',[x0 yb G.w 0.01], ...
        'FaceColor',[0.15 0.55 1],'EdgeColor','none');
    % name + level readout
    text(H.axM,x0+G.w/2,yb+Hd+0.35,names{i},'Color','w', ...
        'HorizontalAlignment','center','FontSize',9);
    H.lvl(i)=text(H.axM,x0+G.w/2,yb+Hd/2,'', 'Color','w', ...
        'HorizontalAlignment','center','FontWeight','bold','FontSize',10);
end
% setpoint markers on the two controlled tanks (1 and 2)
H.sp(1)=line(H.axM,[G.x0(1) G.x0(1)+G.w],[0 0],'Color',[0.2 1 0.3],'LineStyle','--','LineWidth',1.5);
H.sp(2)=line(H.axM,[G.x0(2) G.x0(2)+G.w],[0 0],'Color',[0.2 1 0.3],'LineStyle','--','LineWidth',1.5);
% pump markers
text(H.axM,G.x0(1)+G.w/2,0.6,'Pompe 1','Color',[1 0.9 0.3],'HorizontalAlignment','center','FontSize',8);
text(H.axM,G.x0(2)+G.w/2,0.6,'Pompe 2','Color',[1 0.9 0.3],'HorizontalAlignment','center','FontSize',8);

% ---------- Trend axes ----------
H.axT = axes('Parent',H.fig,'Units','pixels','Position',[470 380 670 260]);
hold(H.axT,'on'); grid(H.axT,'on');
H.ln_h1 =animatedline(H.axT,'Color',[0 0.4 1],'LineWidth',1.6);
H.ln_h2 =animatedline(H.axT,'Color',[0.9 0.2 0.2],'LineWidth',1.6);
H.ln_s1 =animatedline(H.axT,'Color',[0 0.4 1],'LineStyle','--');
H.ln_s2 =animatedline(H.axT,'Color',[0.9 0.2 0.2],'LineStyle','--');
xlabel(H.axT,'Temps [s]'); ylabel(H.axT,'Niveau [cm]');
title(H.axT,'Tendance en direct : h1, h2 et leurs consignes');
ylim(H.axT,[0 P.hmax]);
legend(H.axT,{'h1','h2','consigne1','consigne2'},'Location','northeast');

% ---------- Status readouts ----------
H.state=mkText([470 350 300 22],'Systeme : A L''ARRET',11,'b');
H.txtP1=mkText([470 326 190 20],'Pompe 1 : 0.00 V',10,'n');
H.txtP2=mkText([665 326 190 20],'Pompe 2 : 0.00 V',10,'n');
H.alH1=mkLamp([860 348 120 20],'T1 HAUT');
H.alL1=mkLamp([985 348 120 20],'T1 BAS');
H.alH2=mkLamp([860 326 120 20],'T2 HAUT');
H.alL2=mkLamp([985 326 120 20],'T2 BAS');

% ---------- Controls header ----------
mkText([40 268 400 20],'--- COMMANDES (modifiables pendant la simulation) ---',10,'b');

% ---------- Column A : setpoints + valves ----------
mkText([40 244 180 16],'Consigne Cuve 1 (cm)',9,'n');
H.sl_sp1=mkSlider([40 226 180 18],0,20,S.SP(1),@cbSP1);
H.v_sp1 =mkText([225 226 45 18],sprintf('%.1f',S.SP(1)),9,'n');
mkText([40 200 180 16],'Consigne Cuve 2 (cm)',9,'n');
H.sl_sp2=mkSlider([40 182 180 18],0,20,S.SP(2),@cbSP2);
H.v_sp2 =mkText([225 182 45 18],sprintf('%.1f',S.SP(2)),9,'n');
mkText([40 156 180 16],'Vanne gamma 1',9,'n');
H.sl_g1 =mkSlider([40 138 180 18],0.05,0.95,S.gamma(1),@cbG1);
H.v_g1  =mkText([225 138 45 18],sprintf('%.2f',S.gamma(1)),9,'n');
mkText([40 112 180 16],'Vanne gamma 2',9,'n');
H.sl_g2 =mkSlider([40 94 180 18],0.05,0.95,S.gamma(2),@cbG2);
H.v_g2  =mkText([225 94 45 18],sprintf('%.2f',S.gamma(2)),9,'n');

% ---------- Column B : gains + phase + operating point ----------
mkText([300 244 60 16],'Kp',9,'n');
H.e_kp=uicontrol('Style','edit','Units','pixels','Position',[300 222 70 24], ...
    'String',num2str(S.Kp),'Callback',@cbKp);
mkText([390 244 60 16],'Ki',9,'n');
H.e_ki=uicontrol('Style','edit','Units','pixels','Position',[390 222 70 24], ...
    'String',num2str(S.Ki),'Callback',@cbKi);
H.txtPhase=mkText([300 182 330 22],'',9,'n');
mkText([300 150 260 16],'Point de fonctionnement',9,'n');
H.pop=uicontrol('Style','popupmenu','Units','pixels','Position',[300 126 250 24], ...
    'String',{'P- (gamma=0.70/0.60) minimum phase', ...
              'P+ (gamma=0.43/0.34) non-minimum phase'}, ...
    'Callback',@cbOP);

% ---------- Column C : buttons + help ----------
H.bStart=uicontrol('Style','pushbutton','Units','pixels','Position',[600 220 95 34], ...
    'String','DEMARRER','FontWeight','bold','Callback',@(~,~)setRun(true));
H.bPause=uicontrol('Style','pushbutton','Units','pixels','Position',[700 220 95 34], ...
    'String','PAUSE','Callback',@(~,~)setRun(false));
H.bReset=uicontrol('Style','pushbutton','Units','pixels','Position',[800 220 95 34], ...
    'String','RESET','Callback',@cbReset);
H.txtClock=mkText([600 190 250 20],'t = 0 s',10,'b');
mkText([600 60 540 120], sprintf(['Mode d''emploi :\n' ...
    ' - Appuyer sur DEMARRER, puis bouger les curseurs : le systeme reagit en direct.\n' ...
    ' - Consignes : niveaux voulus pour les cuves 1 et 2.\n' ...
    ' - gamma1+gamma2 > 1  -> phase minimale ;  < 1 -> non-minimale (zero instable).\n' ...
    ' - Kp, Ki : regler les 2 correcteurs PI. RESET remet les cuves a zero.']),9,'n');

% ---------- timer for real-time simulation ----------
S.timer=timer('ExecutionMode','fixedRate','Period',0.05,'BusyMode','drop', ...
    'TimerFcn',@onTick);

updatePhase(); updateGraphics();
start(S.timer);

%% ===================== NESTED FUNCTIONS ====================
    function h=mkText(pos,str,fs,col)
        c=[0 0 0]; if col=='b', fw='bold'; else, fw='normal'; end
        h=uicontrol('Style','text','Units','pixels','Position',pos, ...
            'String',str,'FontSize',fs,'FontWeight',fw,'ForegroundColor',c, ...
            'HorizontalAlignment','left','BackgroundColor',[0.93 0.93 0.95]);
    end
    function h=mkSlider(pos,lo,hi,val,cb)
        h=uicontrol('Style','slider','Units','pixels','Position',pos, ...
            'Min',lo,'Max',hi,'Value',val,'Callback',cb);
    end
    function h=mkLamp(pos,str)
        h=uicontrol('Style','text','Units','pixels','Position',pos, ...
            'String',str,'FontSize',9,'FontWeight','bold', ...
            'ForegroundColor','w','BackgroundColor',[0.25 0.25 0.25]);
    end

    function onTick(~,~)
        if ~isvalid(H.fig), return; end
        if ~S.running, return; end
        for s=1:P.sub, stepSim(); end
        updateGraphics();
    end

    function stepSim()
        h=S.h;
        % --- 2 decentralized PI controllers ---
        e=S.SP - h(1:2);
        vv=S.Kp*e + S.Ki*S.I;
        vs=min(max(vv,0),P.vmax);
        for i=1:2
            if vs(i)==vv(i), S.I(i)=S.I(i)+e(i)*P.dt; end   % anti-windup
        end
        % --- quadruple-tank nonlinear model ---
        A=P.A; a=P.a; g=P.g; k=P.k; gm=S.gamma;
        dh=zeros(4,1);
        dh(1)=-a(1)/A(1)*sqrt(2*g*h(1))+a(3)/A(1)*sqrt(2*g*h(3))+gm(1)*k(1)*vs(1)/A(1);
        dh(2)=-a(2)/A(2)*sqrt(2*g*h(2))+a(4)/A(2)*sqrt(2*g*h(4))+gm(2)*k(2)*vs(2)/A(2);
        dh(3)=-a(3)/A(3)*sqrt(2*g*h(3))+(1-gm(2))*k(2)*vs(2)/A(3);
        dh(4)=-a(4)/A(4)*sqrt(2*g*h(4))+(1-gm(1))*k(1)*vs(1)/A(4);
        S.h=max(h+dh*P.dt,0);
        S.v=vs; S.time=S.time+P.dt;
    end

    function updateGraphics()
        for i=1:4
            fh=(min(S.h(i),P.hmax)/P.hmax)*G.Hd(i);
            set(H.water(i),'Position',[G.x0(i) G.base(i) G.w max(fh,0.001)]);
            set(H.lvl(i),'String',sprintf('%.1f',S.h(i)));
        end
        set(H.sp(1),'YData',G.base(1)+[1 1]*(min(S.SP(1),P.hmax)/P.hmax)*G.Hd(1));
        set(H.sp(2),'YData',G.base(2)+[1 1]*(min(S.SP(2),P.hmax)/P.hmax)*G.Hd(2));
        set(H.txtP1,'String',sprintf('Pompe 1 : %.2f V',S.v(1)));
        set(H.txtP2,'String',sprintf('Pompe 2 : %.2f V',S.v(2)));
        set(H.txtClock,'String',sprintf('t = %.0f s',S.time));
        setLamp(H.alH1,S.h(1)>=S.HH); setLamp(H.alL1,S.h(1)<=S.LL);
        setLamp(H.alH2,S.h(2)>=S.HH); setLamp(H.alL2,S.h(2)<=S.LL);
        addpoints(H.ln_h1,S.time,S.h(1)); addpoints(H.ln_h2,S.time,S.h(2));
        addpoints(H.ln_s1,S.time,S.SP(1)); addpoints(H.ln_s2,S.time,S.SP(2));
        xlim(H.axT,[max(0,S.time-300) max(300,S.time)]);
        drawnow limitrate;
    end

    function setLamp(hh,on)
        if on, set(hh,'BackgroundColor',[1 0.25 0.25]);
        else,  set(hh,'BackgroundColor',[0.25 0.25 0.25]); end
    end

    function updatePhase()
        s=S.gamma(1)+S.gamma(2);
        if s>1
            set(H.txtPhase,'String',sprintf('gamma1+gamma2 = %.2f  ->  phase MINIMALE',s), ...
                'ForegroundColor',[0.1 0.6 0.1]);
        else
            set(H.txtPhase,'String',sprintf('gamma1+gamma2 = %.2f  ->  phase NON-minimale',s), ...
                'ForegroundColor',[0.85 0.4 0]);
        end
    end

    function setRun(tf)
        S.running=tf;
        if tf, set(H.state,'String','Systeme : EN MARCHE','ForegroundColor',[0.1 0.6 0.1]);
        else,  set(H.state,'String','Systeme : EN PAUSE','ForegroundColor',[0.85 0.4 0]); end
    end

    % ---- control callbacks (operator changes, no code editing) ----
    function cbSP1(src,~), S.SP(1)=get(src,'Value'); set(H.v_sp1,'String',sprintf('%.1f',S.SP(1))); end
    function cbSP2(src,~), S.SP(2)=get(src,'Value'); set(H.v_sp2,'String',sprintf('%.1f',S.SP(2))); end
    function cbG1(src,~),  S.gamma(1)=get(src,'Value'); set(H.v_g1,'String',sprintf('%.2f',S.gamma(1))); updatePhase(); end
    function cbG2(src,~),  S.gamma(2)=get(src,'Value'); set(H.v_g2,'String',sprintf('%.2f',S.gamma(2))); updatePhase(); end
    function cbKp(src,~),  x=str2double(get(src,'String')); if ~isnan(x), S.Kp=x; else, set(src,'String',num2str(S.Kp)); end, end
    function cbKi(src,~),  x=str2double(get(src,'String')); if ~isnan(x), S.Ki=x; else, set(src,'String',num2str(S.Ki)); end, end

    function cbOP(src,~)
        if get(src,'Value')==1, S.gamma=[0.70;0.60]; S.SP=[12.4;12.7];
        else,                   S.gamma=[0.43;0.34]; S.SP=[12.6;13.0]; end
        set(H.sl_sp1,'Value',S.SP(1)); set(H.v_sp1,'String',sprintf('%.1f',S.SP(1)));
        set(H.sl_sp2,'Value',S.SP(2)); set(H.v_sp2,'String',sprintf('%.1f',S.SP(2)));
        set(H.sl_g1,'Value',S.gamma(1)); set(H.v_g1,'String',sprintf('%.2f',S.gamma(1)));
        set(H.sl_g2,'Value',S.gamma(2)); set(H.v_g2,'String',sprintf('%.2f',S.gamma(2)));
        updatePhase();
    end

    function cbReset(~,~)
        S.running=false; S.h=[0;0;0;0]; S.I=[0;0]; S.v=[0;0]; S.time=0;
        clearpoints(H.ln_h1); clearpoints(H.ln_h2);
        clearpoints(H.ln_s1); clearpoints(H.ln_s2);
        set(H.state,'String','Systeme : A L''ARRET','ForegroundColor',[0 0 0.8]);
        updateGraphics();
    end

    function onClose(~,~)
        try stop(S.timer); delete(S.timer); catch, end
        delete(H.fig);
    end
end
