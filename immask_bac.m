function [out] = immask_bac(in)
bac_mas = imread('bac_mas.png');
in = flipud(in);
in = imcomplement(in);
out = and(bac_mas,in);
out = flipud(out);
end
