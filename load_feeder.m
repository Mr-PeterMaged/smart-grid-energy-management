function d = load_feeder(p)
%LOAD_FEEDER  Hourly load, solar output and prices for 2013-2014.
t = readtable(fullfile(fileparts(mfilename('fullpath')),'data','feeder.csv'),'Delimiter',','); if iscell(t.local_time)||isstring(t.local_time), d.t = datetime(t.local_time,'InputFormat','yyyy-MM-dd HH:mm'); else, d.t = t.local_time; end
L = t.load_kW; k = find(L<0.5*movmedian(L,5)); L(k) = (L(k-1)+L(k+1))/2;                                                     % the two spring clock changes hold only a quarter of an hour of data
d.load = L; d.T = t.temperature_C; d.sun = t.sun_Wm2; tc = d.T+0.03*d.sun; d.pv = p.pv*max(0,d.sun/1000.*(1-0.004*(tc-25)))*0.86; d.hour = hour(d.t); w = weekday(d.t); d.off = w==1|w==7; h = d.hour+1; d.price = p.price(h); d.price(d.off) = p.wk(h(d.off)); d.month = month(d.t); d.year = year(d.t);
n = day(d.t,'dayofyear'); dec = 0.409*sin(2*pi/365*(n-81)); B = 2*pi*(n-81)/364; eq = 0.1645*sin(2*B)-0.1255*cos(B)-0.025*sin(B); dst = d.t>=datetime(d.year,3,25+0)&d.t<datetime(d.year,10,27); w = pi/12*(d.hour+0.5-dst-9.14/15+eq-12); s = sin(38.72*pi/180)*sin(dec)+cos(38.72*pi/180)*cos(dec).*cos(w); d.clear = 1000*max(0,s).^1.15;           % clear-sky sun, W/m^2
end
