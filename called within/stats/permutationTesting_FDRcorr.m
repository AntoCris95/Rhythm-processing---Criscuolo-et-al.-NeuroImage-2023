

function [p, obsdiff, effectsize, Sign] = permutationTesting_FDRcorr(data1, data2, permutations)

if ~exist('permutations', 'var')
    permutations = 1000;
end

[p, obsdiff, effectsize, p2Adjust] = permutationTest(data1, data2, permutations);
[h, crit_p, adj_ci_cvrg, adj_p] = fdr_bh_pCorr(p2Adjust,.05,'pdep');

if crit_p == 0 % permutation tests significant
    Sign = 1;
else
    Sign = 0;
end