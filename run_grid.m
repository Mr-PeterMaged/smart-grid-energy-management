function r = run_grid(d,i,mode,p,M)
%RUN_GRID  Operate the feeder hour by hour. mode: 'none' (solar only), 'rule' (battery follows the tariff), 'plan' (hourly planning with forecasts M; M = 'perfect' uses the future).
n = numel(i); s = p.E/2; D = zeros(1,p.win); pk = 0; Z = zeros(n,8); H = p.H; plan = strcmp(mode,'plan'); if plan, if ischar(M), N = numel(d.load); j = min(N,i(:)+(0:H-1)); FL = reshape(d.load(j),n,H); FP = reshape(d.pv(j),n,H); else, [FL,FP] = forecast_feeder(M,d,i(:)-1,p); end, end
for k = 1:n, t = i(k); if k==1||d.month(t)~=d.month(t-1), pk = 0; end, L = d.load(t); PV = d.pv(t); u = [0 0 0 inf];
    if strcmp(mode,'rule'), x = L-PV; if d.price(t)<=0.09, u(1) = min(p.P,max(0,p.limit-x)); elseif x<0, u(1) = min(p.P,-x); elseif d.price(t)>=0.15&&(d.off(t)||d.price(t)>0.2), u(1) = -min(p.P,x); end
    elseif plan, j = min(numel(d.price),t+(0:H-1)'); u = plan_day(FL(k,:)',FP(k,:)',d.price(j),s,D,pk,p); end
    fix = L-PV+u(1)-min(u(2),p.flex*L)+max(D(1),u(3))-min(p.limit,max(pk,u(4))); if plan&&fix>0, u(1) = max(-p.P,u(1)-fix); end                    % inside the hour the battery corrects forecast errors that would raise the peak
    c = min(max(u(1),0),(p.E-s)/p.eta); g = min(max(-u(1),0),(s-p.smin*p.E)*p.eta); s = s+p.eta*c-g/p.eta; wait = min(u(2),p.flex*L); back = min(sum(D),max(D(1),u(3))); q = back; for m = 1:p.win, a = min(q,D(m)); D(m) = D(m)-a; q = q-a; end, D = [D(2:end) wait];
    net = L-PV+c-g-wait+back; im = max(0,net); ex = max(0,-net); pk = max(pk,im); Z(k,:) = [L PV im ex c-g s wait back];
end
r.log = Z; r.energy = sum(Z(:,3).*d.price(i(:)))-p.sell*sum(Z(:,4)); m = d.month(i(:)); r.peak = p.peak*sum(accumarray(m,Z(:,3),[12 1],@max)); r.wear = p.wear*0.5*sum(abs(Z(:,5))); r.pay = p.pay*sum(Z(:,7)); r.cost = r.energy+r.peak+r.wear+r.pay; r.over = sum(max(0,Z(:,3)-p.limit)); r.hours = sum(Z(:,3)>p.limit+1); r.max = max(Z(:,3)); r.self = 100*(1-sum(Z(:,4))/sum(Z(:,2))); r.back = sum(Z(:,7))-sum(Z(:,8))-sum(D);
end
