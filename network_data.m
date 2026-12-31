function [A,B] = network_data(d,i)
%NETWORK_DATA  Inputs (columns) and targets for the network: 24 h of load and sun ahead in one shot.
i = i(:)'; H = 24; a = (0:-1:-23)'; L = d.load; k = min(1.2,d.sun./max(50,d.clear)); k(d.clear<50) = 0; q = 2*pi*d.hour(i)'/24; f = (1:H)'; wk = L(i+f-168); n = numel(L); c = min(n,i+f);
A = [L(i+a)./L(i+a-168)-1;k(i+a);wk/12000;d.off(c);d.off(c-24);sin(q);cos(q);sin(2*pi*d.month(i)'/12);cos(2*pi*d.month(i)'/12);d.T(i)'/20]; if nargout>1, B = [min(3,L(c)./wk)-1;k(c)]; end
end
