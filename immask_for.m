function [out] = immask_for(in)
mas = imread('mas.png');
in = flipud(in);
out = and(mas,in);
out = flipud(out);
end
