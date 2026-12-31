function [M,E] = study_forecast()
%STUDY_FORECAST  Train on 2013, test on 2014: load and solar, 1 to 24 hours ahead.
p = grid_params(); d = load_feeder(p); i = find(d.year==2013&(1:numel(d.t))'>400); j = find(d.year==2014); j = j(1:end-24); K = {'week','linear','trees','network'}; f = j+(1:24); L = d.load(f); S = d.pv(f); E = zeros(4,24,2); fprintf('Mean error 1, 6 and 24 h ahead, 2014\n');
for m = 1:4, tic; M{m} = train_forecast(d,i,24,K{m}); [a,b] = forecast_feeder(M{m},d,j,p); E(m,:,1) = 100*mean(abs(a-L))/mean(d.load(j)); E(m,:,2) = 100*mean(abs(b-S))/p.pv; fprintf('  %-8s load %.1f %.1f %.1f %% | sun %.1f %.1f %.1f %% of panel power  (%.0f s)\n',K{m},E(m,[1 6 24],1),E(m,[1 6 24],2),toc); end %#ok<AGROW>
g = figure('Visible','off','Position',[0 0 1050 380]); T = {'Load error (% of mean load)','Solar error (% of panel power)'}; for k = 1:2, subplot(1,2,k); plot(1:24,E(:,:,k)','LineWidth',1.3); xlabel('Hours ahead'); ylabel(T{k}); grid on; ylim([0 inf]); end, legend('last week / yesterday','linear','boosted trees','neural network','Location','southeast'); print(g,'-dpng','-r130','results/forecast.png'); close(g)
end
