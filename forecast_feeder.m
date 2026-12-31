function [L,PV] = forecast_feeder(M,d,i,p)
%FORECAST_FEEDER  Load and solar (kW) for the H hours after each hour in i. Rows: forecasts, columns: hours ahead.
H = M.H; i = i(:); n = numel(i); L = zeros(n,H); K = L; N = numel(d.load); f = i+(1:H); c = min(N,f); C = d.clear(c); C = reshape(C,n,H); wk = reshape(d.load(f-168),n,H);
switch M.kind
    case 'week', k = min(1.2,d.sun./max(50,d.clear)); L = wk; K = reshape(k(f-24),n,H);
    case 'network', A = network_data(d,i); Y = M.net((A-M.mu)./M.sd)'; L = wk.*(1+Y(:,1:H)); K = Y(:,H+1:end);
    otherwise, for h = 1:H, [XL,~,XS] = features_safe(d,i,h,N); if strcmp(M.kind,'linear'), a = [ones(n,1) XL]*M.L{h}; b = [ones(n,1) XS]*M.S{h}; else, a = predict(M.L{h},XL); b = predict(M.S{h},XS); end, L(:,h) = wk(:,h).*(1+a); K(:,h) = b; end
end
T = repmat(d.T(i),1,H); s = min(1.2,max(0,K)).*C; PV = p.pv*max(0,s/1000.*(1-0.004*(T+0.03*s-25)))*0.86;
end
function [XL,yL,XS] = features_safe(d,i,h,N), if any(i+h>N), for f = {'load','hour','off','month','clear','sun','T'}, v = d.(f{1}); d.(f{1}) = [v;v(end-167:end-168+h)]; end, end, [XL,yL,XS] = features(d,i,h); end
