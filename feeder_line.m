function [z,load,solar,batt] = feeder_line()
%FEEDER_LINE  Series impedance of the 8 sections in ohm, and where load, solar and battery sit along the line.
z = [0.35 0.35 0.3 0.3 0.25 0.25 0.25 0.2].*(0.13+0.11j)*2.0; load = [2 2 1.5 1.5 1 1 0.5 0.5]/10; solar = [0 1 1 2 2 2 1 1]/10; batt = [0 0 0 1 0 0 0 0];
end
