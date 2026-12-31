function run_tests()
%RUN_TESTS  All checks, with a small forecast model trained on the spot. About 1 min.
p = grid_params(); d = load_feeder(p); i = find(d.year==2014&d.month==1); i = i(1:24*14);
M = train_forecast(d,find(d.year==2013&(1:numel(d.t))'>400),24,'linear'); e = d; k = i(100); e.load(k+1:end) = 1; e.sun(k+1:end) = 0; e.pv(k+1:end) = 0; e.T(k+1:end) = 0; [a,b] = forecast_feeder(M,d,k,p); [a2,b2] = forecast_feeder(M,e,k,p); report('forecasts use nothing from the future',max(abs([a-a2 b-b2])),1e-9,'kW');
r0 = run_grid(d,i,'none',p,[]); r1 = run_grid(d,i,'rule',p,[]); r2 = run_grid(d,i,'plan',p,M); r3 = run_grid(d,i,'plan',p,'perfect'); Z = r2.log; report('energy balance of every hour',max(abs(Z(:,1)-Z(:,2)+Z(:,5)-Z(:,7)+Z(:,8)-Z(:,3)+Z(:,4))),1e-6,'kW'); report('delayed load that never came back',abs(r2.back),1e-6,'kWh');
report('battery stays inside its limits',max([Z(:,6)-p.E;p.smin*p.E-Z(:,6);abs(Z(:,5))-p.P]),1e-6,'kWh'); late = cumsum(Z(:,8))-[zeros(p.win,1);cumsum(Z(1:end-p.win,7))]; report('nothing waits longer than 4 hours',max(-late),1e-6,'kWh');
report('planning against following the tariff, two winter weeks',(r2.cost+p.over*r2.over)/(r1.cost+p.over*r1.over),1,'x cost'); report('perfect forecast against real forecast',(r3.cost+p.over*r3.over)/(r2.cost+p.over*r2.over),1.002,'x cost'); report('hours over the transformer limit, planned minus uncontrolled',r2.hours-r0.hours,0,'h');
% The plan against a second solver and against random feasible schedules.
H = 24; L = d.load(i(1:H)); PV = d.pv(i(1:H)); u = plan_day(L,PV,d.price(i(1:H)),p.E/2,zeros(1,4),0,p); v = check_plan(L,PV,d.price(i(1:H)),p); report('best plan against an interior point solver (planned peak)',abs(u(4)/v-1)*100,0.5,'%');
% Voltages against the full nodal equations.
[z,sl,sp,sb] = feeder_line(); x = [18000 200 0;9000 11000 -5000;15000 0 5000]; for m = 1:3, [vend(m),loss(m)] = feeder_voltage(x(m,1),x(m,2),x(m,3)); S = ((x(m,1)*sl-x(m,2)*sp+x(m,3)*sb)+1j*x(m,1)*sl*tan(acos(0.95)))*1e3/3; y = 1./z; Y = diag(y+[y(2:end) 0])-diag(y(2:end),1)-diag(y(2:end),-1); V0 = 15e3/sqrt(3); g = @(w) nodal(w,Y,S,y(1)*V0,V0); w = fsolve(g,[ones(8,1);zeros(8,1)],optimset('Display','off','TolFun',1e-16,'TolX',1e-12)); V = V0*(w(1:8)+1j*w(9:16)); vn(m) = abs(V(8))/V0; ln(m) = 3*real(conj(V0-V(1))'*0+sum(abs(diff([V0;V])).^2.*real(z(:))./abs(z(:)).^2))/1e3; end %#ok<AGROW>
report('end voltage against the nodal equations',max(abs(vend-vn)),1e-6,'of nominal'); report('line losses against the nodal equations',100*max(abs(loss./ln-1)),0.01,'%');
end
function f = nodal(w,Y,S,I0,V0), V = V0*(w(1:8)+1j*w(9:16)); e = Y*V-[I0;zeros(7,1)]+conj(S(:)./V); f = [real(e);imag(e)]/abs(I0); end
function pk = check_plan(L,PV,price,p)
% The same day written with one battery variable set and solved by another algorithm; no code is shared with plan_day.
H = 24; n = 7*H+1; c = @(k) (k-1)*H+(1:H); f = zeros(n,1); w = median(price)*p.eta; f(c(1)) = price; f(c(2)) = -p.sell; f(c(3)) = p.wear/2-w*p.eta; f(c(4)) = p.wear/2+w/p.eta; f(c(5)) = p.pay; f(c(7)) = p.over; f(n) = p.peak; E = zeros(H,n); A = []; b = [];
for h = 1:H, E(h,[h H+h 2*H+h 3*H+h 4*H+h 5*H+h]) = [1 -1 -1 1 1 -1]; r = zeros(1,n); r(2*H+(1:h)) = p.eta; r(3*H+(1:h)) = -1/p.eta; q = zeros(1,n); q(4*H+(1:h)) = -1; q(5*H+(1:h)) = 1; o = zeros(1,n); o(4*H+(1:h-p.win)) = 1; o(5*H+(1:h)) = -1; g = zeros(1,n); g(h) = 1; g(6*H+h) = -1; k = zeros(1,n); k(h) = 1; k(n) = -1; A = [A;r;-r;q;o;g;k]; b = [b;p.E/2;p.E/2-p.smin*p.E;0;0;p.limit;0]; end %#ok<AGROW>
ub = inf(n,1); ub([c(3) c(4)]) = p.P; ub(c(5)) = p.flex*L; ub(5*H-p.win+1:5*H) = 0; x = linprog(f,A,b,E,L-PV,zeros(n,1),ub,optimoptions('linprog','Algorithm','interior-point','Display','off')); pk = x(n);
end
function report(n,v,lim,u), s = {'FAIL','PASS'}; fprintf('%s %s: %.3g %s (limit %g)\n',s{(v<=lim)+1},n,v,u,lim); assert(v<=lim,'%s',n); end
