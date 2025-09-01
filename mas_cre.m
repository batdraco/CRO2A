function [out_mas] = mas_cre(lat,lon,tra_siz)

mas = ncread('Glo_Mas.nc','lsm');
mas = mas';

mas_lat = ncread('Glo_Mas.nc','latitude');
mas_lon = ncread('Glo_Mas.nc','longitude');

mas_ras = imref2d([size(mas,1), size(mas,2)]);
mas_ras.XWorldLimits = [min(mas_lon,[],'All'), max(mas_lon,[],'All')];
mas_ras.YWorldLimits = [min(mas_lat,[],'All'), max(mas_lat,[],'All')];

[ori_min_lat,ori_max_lat] = bounds(lat,'All');
[ori_min_lon,ori_max_lon] = bounds(lon,'All');

% if sum([ori_min_lon,ori_max_lon] < 0)
%     mas_lon = mas_lon - 180; 
%     mas_ras.XWorldLimits = [min(mas_lon,[],'All'), max(mas_lon,[],'All')];
%     mas_ras.YWorldLimits = [min(mas_lat,[],'All'), max(mas_lat,[],'All')];
% end

[loc_lat(:,1),loc_lon(:,1)] = worldToSubscript(mas_ras,ori_min_lon,ori_min_lat);
[loc_lat(:,2),loc_lon(:,2)] = worldToSubscript(mas_ras,ori_max_lon,ori_max_lat);

loc_lat = sort(size(mas,1) - loc_lat + 1,'Ascend');
loc_lon = sort(loc_lon,'Ascend');

out_mas = mas(loc_lat(1):loc_lat(2),loc_lon(1):loc_lon(2));
% out_mas_1 = mas(loc_lat(1):loc_lat(2),loc_lon(1):size(mas,2));
% out_mas_2 = mas(loc_lat(1):loc_lat(2),1:loc_lon(2));
% out_mas = [out_mas_1,out_mas_2]
out_mas = imresize(out_mas,[tra_siz(2),tra_siz(1)]);
out_mas = fliplr(imbinarize(out_mas'));

save('out_mas.mat','out_mas');

end
