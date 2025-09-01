function [out] = immask_sco(in)
sco_mas = imread('sco_mas.png');
in = flipud(in);
out = and(imcomplement(sco_mas),in);
out = flipud(out);
end
