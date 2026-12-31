function u = plan_day(L,PV,price,s,D,pk,p)
%PLAN_DAY  Cheapest plan for the next H hours as a linear program. Returns the first hour's battery power, waiting and returning load, and the planned peak.
% L, PV, price: columns for H hours; s: stored energy; D: loads still waiting, by age (oldest first); pk: highest import this month so far.
persistent A0 b0 Aeq H0 o
H = numel(L); I = eye(H); Z = zeros(H); C = tril(ones(H)); w = p.win; if isempty(A0)||H0~=H, H0 = H; o = optimoptions('linprog','Display','off','Algorithm','dual-simplex');
    % x = [import export charge discharge wait return over ; peak]
    Aeq = [I -I -I I I -I Z zeros(H,1)]; S = [Z Z p.eta*C -C/p.eta Z Z Z zeros(H,1)]; Q = [Z Z Z Z circ(H,w) -C Z zeros(H,1)]; W = [Z Z Z Z -C C Z zeros(H,1)]; A0 = [S;-S;Q;W;I Z Z Z Z Z -I zeros(H,1);I Z Z Z Z Z Z -ones(H,1)]; end
due = zeros(H,1); c = cumsum(D(:)); due(1:min(H,w)) = c(1:min(H,w)); due(min(H,w)+1:end) = c(end); b = [(p.E-s)*ones(H,1);(s-p.smin*p.E)*ones(H,1);-due;c(end)*ones(H,1);p.limit*ones(H,1);zeros(H,1)];
v = p.wear*0.5*ones(H,1); f = [price;-p.sell*ones(H,1);v;v;p.pay*ones(H,1);zeros(H,1);p.over*ones(H,1);p.peak]; vend = median(price)*p.eta; f(2*H+1:3*H) = f(2*H+1:3*H)-vend*p.eta; f(3*H+1:4*H) = f(3*H+1:4*H)+vend/p.eta;              % energy left at the end keeps its value
ub = [inf(2*H,1);p.P*ones(2*H,1);p.flex*L;inf(2*H,1);inf]; ub(5*H-w+1:5*H) = 0; lb = [zeros(7*H,1);pk]; [x,~,e] = linprog(f,A0,b,Aeq,L-PV,lb,ub,o); if e<1, u = [0 0 D(1) max(pk,p.limit)]; return, end, u = [x(2*H+1)-x(3*H+1) x(4*H+1) x(5*H+1) x(end)];
end
function Q = circ(H,w), Q = zeros(H); for h = w+1:H, Q(h,1:h-w) = 1; end, end
