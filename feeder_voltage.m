function [vend,loss,V,I] = feeder_voltage(L,PV,B)
%FEEDER_VOLTAGE  Voltages on a radial 15 kV line with 8 nodes, solved by sweeps for all hours at once.
% L, PV, B: load, solar and battery charging in kW per hour. vend: end of line, share of nominal; loss in kW.
[z,sl,sp,sb] = feeder_line(); L = L(:); P = (L*sl-PV(:)*sp+B(:)*sb)*1e3; Q = L*sl*tan(acos(0.95))*1e3; S = (P+1j*Q)/3; V0 = 15e3/sqrt(3); V = V0*ones(size(S)); for k = 1:60, I = conj(S./V); J = fliplr(cumsum(fliplr(I),2)); W = V0-cumsum(J.*z,2); e = max(abs(W(:)-V(:))); V = W; if e<1e-6, break, end, end
vend = abs(V(:,end))/V0; loss = 3*sum(abs(J).^2.*real(z),2)/1e3;
end
