function [XL,yL,XS,yS,wk] = features(d,i,h)
%FEATURES  Inputs for a forecast issued after hour i for hour i+h. Everything used is known at hour i.
i = i(:); j = i+h; L = d.load; wk = L(j-168); r = @(k) L(k)./L(k-168)-1; H = d.hour(j); o = d.off(j); q = 2*pi*H/24; m = movmean(L,[23 0]); n = min(j-24*ceil(h/24),i);
XL = [r(i) r(i-1) r(i-2) r(n) m(i)./m(i-168)-1 sin(q) cos(q) sin(2*q) cos(2*q) o d.off(max(1,j-24)) d.T(i)-d.T(i-168) d.T(i) sin(2*pi*d.month(j)/12) cos(2*pi*d.month(j)/12) H wk/mean(L(1:8000))];
yL = min(3,L(min(j,end))./wk)-1; k = d.sun./max(50,d.clear); k(d.clear<50) = nan; k = min(1.2,fillmissing(k,'previous','EndValues','nearest')); a = movmean(k,[5 0]); b = movmean(k,[23 0]); XS = [k(i) k(i-1) a(i) b(i) k(n) d.clear(j)/1000 sin(q) cos(q) sin(2*pi*d.month(j)/12) cos(2*pi*d.month(j)/12) d.T(i)-d.T(i-24)]; yS = k(j); 
end
