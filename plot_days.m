function plot_days(d,i,r0,r5,p)
%PLOT_DAYS  The three days around the highest import, without control and planned.
[~,k] = max(r0.log(:,3)); k = floor((k-1)/24)*24+(-23:48); g = figure('Visible','off','Position',[0 0 1150 460]); subplot(1,2,1); t = d.t(i(k)); plot(t,r0.log(k,3)/1e3,t,r5.log(k,3)/1e3,'LineWidth',1.3); hold on; plot(t([1 end]),p.limit/1e3*[1 1],'r--'); ylabel('Import (MW)'); legend('solar only','planned','transformer limit','Location','southoutside','Orientation','horizontal'); title('The hardest three days of 2014'); grid on
subplot(1,2,2); yyaxis left; plot(t,r5.log(k,6)/1e3,'LineWidth',1.3); ylabel('Battery (MWh)'); yyaxis right; bar(t,[r5.log(k,7) -r5.log(k,8)]/1e3,'stacked','FaceAlpha',.5); ylabel('Load delayed (+) and made up (-), MW'); grid on; print(g,'-dpng','-r130','results/days.png'); close(g);
end
