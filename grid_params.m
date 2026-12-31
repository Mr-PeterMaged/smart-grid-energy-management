function p = grid_params()
%GRID_PARAMS  A 15 kV feeder with 157 customers (about 21 MW peak), solar panels and one battery. kW, kWh, euro.
p.pv = 14000; p.E = 12000; p.P = 5000; p.eta = 0.95; p.smin = 0.1; p.wear = 0.02;               % solar peak, battery energy and power, one-way efficiency, wear cost per kWh moved
p.flex = 0.08; p.win = 4; p.pay = 0.03;                                      % share of load that may wait, hours it may wait, payment per kWh moved
p.limit = 17000; p.over = 1.0; p.peak = 1.5;                                 % transformer limit, penalty per kWh above it, monthly charge per kW of highest import
p.sell = 0.045; p.H = 24;                                                    % price for exported energy, planning horizon
p.price = 0.17*ones(24,1); p.price([1:2 7:8 23:24]) = 0.115; p.price(3:6) = 0.09; p.price([10:12 19:21]) = 0.24;    % workday tariff by hour, illustrative
p.wk = 0.115*ones(24,1); p.wk(3:6) = 0.09; p.wk([11:13 20:22]) = 0.15;                   % weekend tariff
end
