function M = train_forecast(d,i,H,kind)
%TRAIN_FORECAST  Forecast load and sunshine 1..H hours ahead from past measurements only. i: rows to learn from.
% kind: 'week' (same hour last week, no training), 'linear', 'trees' (boosted), 'network'.
M.kind = kind; M.H = H; if strcmp(kind,'week'), return, end, i = i(i>400&i<=numel(d.load)-H);
if strcmp(kind,'network'), [A,B] = network_data(d,i); M.mu = mean(A,2); M.sd = std(A,0,2)+1e-6; rng(1); n = feedforwardnet(30,'trainscg'); n.trainParam.epochs = 600; n.trainParam.showWindow = false; v = mod(floor((1:numel(i))/168),5)==2; n.divideFcn = 'divideind'; n.divideParam.trainInd = find(~v); n.divideParam.valInd = find(v); n.divideParam.testInd = []; n.performParam.regularization = 0.02; M.net = train(n,(A-M.mu)./M.sd,B); return, end
for h = 1:H, [XL,yL,XS,yS] = features(d,i,h); if strcmp(kind,'linear'), M.L{h} = ridge(yL,XL,1,0); M.S{h} = ridge(yS,XS,1,0); else, t = templateTree('MinLeafSize',20,'MaxNumSplits',30); M.L{h} = compact(fitrensemble(XL,yL,'Method','LSBoost','NumLearningCycles',80,'LearnRate',0.1,'Learners',t)); M.S{h} = compact(fitrensemble(XS,yS,'Method','LSBoost','NumLearningCycles',50,'LearnRate',0.1,'Learners',t)); end, end
end
