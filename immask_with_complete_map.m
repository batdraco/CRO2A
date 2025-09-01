function [out] = immask_with_complete_map(in)
mas = imread('mas.png');
% figure(50)
% mas = flipud(mas);
in = flipud(in);
% % % figure(250)
% % % imshowpair(mas,in,'Montage')
% montage({flipud(mas),in,and(mas,in)},'Size',[1,3])
% pause(2.5)
% pause(1)
% out = flipud(and(mas,in));
out = and(mas,in);
out = flipud(out);
end
