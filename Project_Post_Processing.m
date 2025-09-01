%% Project #2 - Post-Processing
% David Matajira Rueda, B.Eng, M.Eng, D.Eng
% david.matajira-rueda@univ-reims.fr
% Reims - France
% Université de Reims Champagne-Ardenne - URCA
%
% June - 2023 - Last revision: April - 2024
% Functions: Project_Pre_Processing Project_Post_Processing
% Subfunctions: None
% Required *.m-files: None
% Required *.mat-files: Process opt_loc_xy cur_tow ras fol
% Others: None

% Principal Investigator: Dr. Thomas Lauvaux

function [output] = Project_Post_Processing(input)

% close all

%% Global variables and others
global Back colors

%% LaTex enviroment
Back      = 0;      % Back - Background color: White: 0 - Black: 1
LaTex_Script;

%% Warnings and errors
warning('off','all');

%% Engineering format
format short;

%% Complementary variables
ini_tim_pos = tic;  % Starting time on

plo = input.plo;
sav = input.sav;
bac = input.bac;
ras = input.ras;
RAS = input.RAS;
tow = input.tow;
cou = input.cou;
wid = input.wid;
hei = input.hei;
lat = input.lat;
lon = input.lon;
sou = input.sou;
sco = input.sco;
dis = input.dis;
num_cla = input.num_cla;
sol_cen = input.sol_cen;
% sol_cen_cla = input.sol_cen_cla;
per_res = input.per_res;
% dat_ima = input.dat_ima;
% bin_ima = input.bin_ima;

sel_dis = input.sel_dis;
max_ite = input.max_ite;
max_rep = input.max_rep;

res_fol = input.res_fol;

sta_rel = 25;

%% Data loading
if sou == 1
     load('Process.mat');
end

%% To normalize
% Selecting coordinate reference system
geocrs(4326); % WGS84
projcrs(3857); % WGS 84 / Pseudo-Mercator
% profile on

%% Function conversion

%% Post-processing
if sou == 1
     sound(y1,fs);
     pause(1);
     sound(y7,fs);
end

% Including the weight for current location information
[tem_clu_row,tem_clu_col] = size(sol_cen);
% tem_sco = flipud(sco);
tem_sco = sco;
% for i = 1:tem_clu_row
%      sol_cen(i,2),sol_cen(i,1)
%      sol_cen(i,3) = tem_sco(sol_cen(i,2),sol_cen(i,1));
% end
for i = 1:tem_clu_row
     sol_cen = ([sol_cen;repmat([sol_cen(i,1),sol_cen(i,2)],[round(tem_sco(sol_cen(i,2),sol_cen(i,1))/10,0),1])]);
end

% Including the weight for current tower information
% if ~isnan(tow)
%      sol_cen = [sol_cen;[tow,round(0.025*cou,0)*tem_clu_row*ones(size(tow,1),1)]];
% end
if ~isnan(tow)
     sol_cen = [sol_cen;repmat(tow,[round(0.025*cou,0)*tem_clu_row,1])];
end

% sol_cen = gather(sol_cen);

% % % if raw == 1
% % %      load('out_mas.mat');
% % %      mas = flipud(out_mas');
% % %      eli = [];
% % %      for i = 1:size(sol_cen,1)
% % %           if mas(hei + 1 - sol_cen(i,2),sol_cen(i,1)) == 0
% % %                eli = [eli;i];
% % %           end
% % %      end
% % % end
% % % 
% % % sol_cen(eli,:) = [];

gpu_dat_pos = gpuArray(sol_cen);

% k-means clustering
% [gen_loc_cla_0,gen_tes_cen_0,sumd_pos1_0,D_pos1_0] = kmeans(sol_cen(:,1:2),num_cla,'Distance',sel_dis,'EmptyAction','Singleton','OnlinePhase','On','MaxIter',max_ite,'Replicates',sta_rel*max_rep,'Start','Uniform','Options',statset('Display',dis,'UseParallel',1));

% k-medoids clustering
[gen_loc_cla_0_gpu,gen_tes_cen_0_gpu,sumd_pos1_0_gpu,D_pos1_0_gpu] = kmedoids(gpu_dat_pos,num_cla,'OnlinePhase','On','Distance',sel_dis,'Options',statset('Display',dis,'MaxIter',max_ite,'UseParallel',1),'Replicates',(1/num_cla)*num_cla*max_rep,'PercentNeighbors',48/size(sol_cen,1),'Start','Sample');
% [gen_loc_cla_0,gen_tes_cen_0,sumd_pos1_0,D_pos1_0] = kmedoids(sol_cen(:,1:2),num_cla,'OnlinePhase','On','Distance',sel_dis,'Options',statset('Display',dis,'MaxIter',max_ite,'UseParallel',1),'Replicates',(2/num_cla)*num_cla*max_rep,'PercentNeighbors',48/size(sol_cen,1),'Start','Sample');

gen_loc_cla_0 = gather(gen_loc_cla_0_gpu);
gen_tes_cen_0 = gather(gen_tes_cen_0_gpu);
sumd_pos1_0 = gather(sumd_pos1_0_gpu);
D_pos1_0 = gather(D_pos1_0_gpu);

[gen_tes_cen_0(:,2),gen_tes_cen_0(:,1)] = worldToSubscript(RAS,gen_tes_cen_0(:,1),gen_tes_cen_0(:,2));

if sou == 1
     sound(y16,fs);
end

if plo == 1
     figure(1)
     gscatter(sol_cen(:,1),sol_cen(:,2),gen_loc_cla_0) %,[],colors(i,:),'Filled','o')
     xlabel('Width')
     ylabel('Height')
     legend('Off')
     axis tight
     axis on
     xlim([1,wid])
     ylim([1,hei])
     hold on
     plot(gen_tes_cen_0(:,1),gen_tes_cen_0(:,2),'LineStyle','None','Marker','^','MarkerSize',5,'MarkerEdgeColor','k')%,'MarkerFaceColor',colors(i,:)
     hold off
     if sav == 1
          fig_nam = 'pos_pro_1';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
     end
end

for j = 1:num_cla
     gen_tes_cen_0(j,3) = tem_sco(gen_tes_cen_0(j,2),gen_tes_cen_0(j,1));
     gen_tes_cen_0(j,4) = (100/cou).*tem_sco(gen_tes_cen_0(j,2),gen_tes_cen_0(j,1));
end

per = 0:100/per_res:100;

for j = 1:num_cla
     for i = 1:per_res
          gen_tes_cen_0(per(i) <= gen_tes_cen_0(:,4),5) = per(i+1);
     end
end

lat_0 = [];
lon_0 = [];

[lat_0(:,:),lon_0(:,:)] = intrinsicToGeographic(ras,gen_tes_cen_0(:,1),gen_tes_cen_0(:,2));

if plo == 1
     figure(9)
     geobubble(lat_0,lon_0,gen_tes_cen_0(:,4),categorical(gen_tes_cen_0(:,5)));%,'ColorData',categorical(i))%,'MapLayout','maximized')
     geobasemap satellite %topographic %streets
     geolimits([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')])
     title(['Overall performance of the monitoring network ~',num2str(mean(gen_tes_cen_0(:,5)))])
     if sav == 1
          fig_nam = 'pos_pro_2';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
     end
end

to_min_0 = sum(sumd_pos1_0 - exp(log10(sumd_pos1_0)).*(gen_tes_cen_0(:,3)),2);

new_sta_poi = 'Uniform';

new_sta_poi = gen_tes_cen_0(:,1:2);

rep = sta_rel;

while rep > 0
     % [gen_loc_cla(:,rep),gen_tes_cen(:,1:2,rep),sumd_pos1(:,rep),D_pos1] = kmeans(sol_cen(:,1:2),num_cla,'Distance',sel_dis,'EmptyAction','Singleton','OnlinePhase','On','MaxIter',max_ite,'Replicates',sta_rel*max_rep,'Start',new_sta_poi,'Options',statset('Display',dis,'UseParallel',1));

     [gen_loc_cla_gpu(:,rep),gen_tes_cen_gpu(:,1:2,rep),sumd_pos1_gpu(:,rep),D_pos1_gpu] = kmedoids(gpu_dat_pos,num_cla,'OnlinePhase','On','Distance',sel_dis,'Options',statset('Display',dis,'MaxIter',max_ite,'UseParallel',0),'Replicates',(1/num_cla)*num_cla*max_rep,'PercentNeighbors',48/size(sol_cen,1),'Start','Sample'); %new_sta_poi(randperm(num_cla,num_cla),:)
     % [gen_loc_cla(:,rep),gen_tes_cen(:,1:2,rep),sumd_pos1(:,rep),D_pos1] = kmedoids(sol_cen(:,1:2),num_cla,'OnlinePhase','On','Distance',sel_dis,'Options',statset('Display',dis,'MaxIter',max_ite,'UseParallel',0),'Replicates',(2/num_cla)*num_cla*max_rep,'PercentNeighbors',48/size(sol_cen,1),'Start','Plus');
     rep = rep - 1;
end

gen_loc_cla = gather(gen_loc_cla_gpu);
gen_tes_cen = gather(gen_tes_cen_gpu);
sumd_pos1 = gather(sumd_pos1_gpu);
D_pos1 = gather(D_pos1_gpu);

for i = 1:sta_rel
     [gen_tes_cen(:,2,i),gen_tes_cen(:,1,i)] = worldToSubscript(RAS,gen_tes_cen(:,1,i),gen_tes_cen(:,2,i));
end

% gen_tes_cen = fliplr(gen_tes_cen);

com_sol = [];

for k = 1:sta_rel
     for j = 1:num_cla
          gen_tes_cen(j,3,k) = tem_sco(gen_tes_cen(j,2,k),gen_tes_cen(j,1,k));
          gen_tes_cen(j,4,k) = (100/cou).*tem_sco(gen_tes_cen(j,2,k),gen_tes_cen(j,1,k));
          par_eva_tes_cen(j,1,k) = (100/cou).*tem_sco(gen_tes_cen(j,2,k),gen_tes_cen(j,1,k));
     end
     tem_sol(:,1:4) = gen_tes_cen(1:end,1:4,k);
     com_sol = [com_sol;tem_sol];
     eva_tes_cen(k,1) = sum(gen_tes_cen(1:num_cla,3,k));
     tot_eva_tes_cen(1,1,k) = (100/cou)*mean(gen_tes_cen(1:num_cla,3,k));
end

for i = 1:sta_rel
     [sor_val,sor_loc] = sort(gen_tes_cen(:,1,i),'Ascend');
     gen_tes_cen(:,:,i) = gen_tes_cen(sor_loc,:,i);
end

new_sta_poi = [];

for i = 1:num_cla
     [tem_val_bes,tem_loc_bes] = max(gen_tes_cen(i,4,1:sta_rel));
     new_sta_poi(i,1:4) = gen_tes_cen(i,1:4,tem_loc_bes);
end

[val_bes,loc_bes] = max(tot_eva_tes_cen,[],'All');

per = 0:100/per_res:100;

for k = 1:sta_rel
     for j = 1:num_cla
          for i = 1:per_res
               gen_tes_cen(per(i) <= gen_tes_cen(:,4,k),5,k) = per(i+1);
          end
     end
end

for j = 1:num_cla
     for i = 1:per_res
          com_sol(per(i) <= com_sol(:,4),5) = per(i+1);
     end
end

[lat_bes(:,:),lon_bes(:,:)] = intrinsicToGeographic(ras,gen_tes_cen(:,1,loc_bes),gen_tes_cen(:,2,loc_bes));

if plo == 1
     figure(12)
     geobubble(lat_bes,lon_bes,gen_tes_cen(:,4,loc_bes),categorical(gen_tes_cen(:,5,loc_bes)));%,'ColorData',categorical(i))%,'MapLayout','maximized')
     geobasemap satellite %topographic %streets
     geolimits([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')])
     title(['Overall performance of the monitoring network ~',num2str(mean(gen_tes_cen(:,5,loc_bes)))])
     if sav == 1
          fig_nam = 'pos_pro_3';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
     end
end

to_min_bes = sum(sumd_pos1(:,loc_bes) - exp(log10(sumd_pos1(:,loc_bes))).*(gen_tes_cen(:,3,loc_bes)),2);

lat_com = [];
lon_com = [];

[lat_com(:,:),lon_com(:,:)] = intrinsicToGeographic(ras,com_sol(:,1),com_sol(:,2));

if plo == 1
     figure(13)
     geobubble(lat_com,lon_com,com_sol(:,4),categorical(com_sol(:,5)));%,'ColorData',categorical(i))%,'MapLayout','maximized')
     geobasemap satellite %topographic %streets
     geolimits([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')])
     if sav == 1
          fig_nam = 'pos_pro_4';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
     end
end

if plo == 1
     figure(17)
     gscatter(sol_cen(:,1),sol_cen(:,2),gen_loc_cla(:,loc_bes)) %,[],colors(i,:),'Filled','o')
     xlabel('Width')
     ylabel('Height')
     legend('Off')
     axis tight
     axis on
     xlim([1,wid])
     ylim([1,hei])
     hold on
     plot(gen_tes_cen(:,1,loc_bes),gen_tes_cen(:,2,loc_bes),'LineStyle','None','Marker','^','MarkerSize',5,'MarkerEdgeColor','k')%,'MarkerFaceColor',colors(i,:)
     hold off
     if sav == 1
          fig_nam = 'pos_pro_6';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
     end
end

loc_bes

gen_tes_cen_opt_0 = gen_tes_cen_0.*(gen_tes_cen_0(:,4) > gen_tes_cen(:,4,loc_bes)) + gen_tes_cen(:,:,loc_bes).*(gen_tes_cen(:,4,loc_bes) >= gen_tes_cen_0(:,4));
gen_tes_cen_opt = gen_tes_cen_0.*(sum(gen_tes_cen_0(:,4) > gen_tes_cen(:,4,loc_bes)) > sum(gen_tes_cen(:,4,loc_bes) >= gen_tes_cen_0(:,4))) + gen_tes_cen(:,:,loc_bes).*(sum(gen_tes_cen(:,4,loc_bes) >= gen_tes_cen_0(:,4)) >= sum(gen_tes_cen_0(:,4) > gen_tes_cen(:,4,loc_bes)));
gen_loc_cla_opt = gen_loc_cla_0.*(sum(gen_tes_cen_0(:,4) > gen_tes_cen(:,4,loc_bes)) > sum(gen_tes_cen(:,4,loc_bes) >= gen_tes_cen_0(:,4))) + gen_loc_cla.*(sum(gen_tes_cen(:,4,loc_bes) >= gen_tes_cen_0(:,4)) >= sum(gen_tes_cen_0(:,4) > gen_tes_cen(:,4,loc_bes)));

bes_fla_0 = (gen_tes_cen_0(:,4) > gen_tes_cen(:,4,loc_bes));
sum(bes_fla_0)
bes_fla = (gen_tes_cen(:,4,loc_bes) >= gen_tes_cen_0(:,4));
sum(bes_fla)

sta_poi_opt = gen_tes_cen_0.*(gen_tes_cen_0(:,4) > gen_tes_cen(:,4,loc_bes)) + gen_tes_cen(:,:,loc_bes).*(gen_tes_cen(:,4,loc_bes) >= gen_tes_cen_0(:,4));

% % % %%%
% % %
% % % % gpu_dat_pos = gpuArray(sol_cen);
% % %
% % % % k-means clustering
% % % % [gen_loc_cla_0,gen_tes_cen_0,sumd_pos1_0,D_pos1_0] = kmeans(sol_cen(:,1:2),num_cla,'Distance',sel_dis,'EmptyAction','Singleton','OnlinePhase','On','MaxIter',max_ite,'Replicates',sta_rel*max_rep,'Start','Uniform','Options',statset('Display',dis,'UseParallel',1));
% % %
% % % % k-medoids clustering
% % % [gen_loc_cla_opt_gpu,gen_tes_cen_opt_gpu,sumd_pos1_opt_gpu,D_pos1_opt_gpu] = kmedoids(gpu_dat_pos,num_cla,'OnlinePhase','On','Distance',sel_dis,'Options',statset('Display',dis,'MaxIter',1,'UseParallel',1),'Replicates',1,'PercentNeighbors',1e-10,'Start',sta_poi_opt(:,1:2));
% % % % [gen_loc_cla_0,gen_tes_cen_0,sumd_pos1_0,D_pos1_0] = kmedoids(sol_cen(:,1:2),num_cla,'OnlinePhase','On','Distance',sel_dis,'Options',statset('Display',dis,'MaxIter',max_ite,'UseParallel',1),'Replicates',(2/num_cla)*num_cla*max_rep,'PercentNeighbors',48/size(sol_cen,1),'Start','Plus');
% % %
% % % gen_loc_cla_opt = gather(gen_loc_cla_opt_gpu);
% % % gen_tes_cen_opt = gather(gen_tes_cen_opt_gpu);
% % % sumd_pos1_opt = gather(sumd_pos1_opt_gpu);
% % % D_pos1_opt = gather(D_pos1_opt_gpu);
% % %
% % % [gen_tes_cen_opt(:,2),gen_tes_cen_opt(:,1)] = worldToSubscript(RAS,gen_tes_cen_opt(:,1),gen_tes_cen_opt(:,2));
% % %
% % % %%%
% % %
[lat_bes_opt(:,:),lon_bes_opt(:,:)] = intrinsicToGeographic(ras,gen_tes_cen_opt(:,1),gen_tes_cen_opt(:,2));

% % % gen_tes_cen_opt(:,3:5) = gen_tes_cen_0(:,3:5).*(gen_tes_cen_0(:,4) > gen_tes_cen(:,4,loc_bes)) + gen_tes_cen(:,3:5,loc_bes).*(gen_tes_cen(:,4,loc_bes) >= gen_tes_cen_0(:,4));

if plo == 1
     figure(19)
     geobubble(lat_bes_opt,lon_bes_opt,gen_tes_cen_opt(:,4),categorical(gen_tes_cen_opt(:,5)));%,'ColorData',categorical(i))%,'MapLayout','maximized')
     geobasemap satellite %topographic %streets
     geolimits([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')])
     title(['Overall performance of the monitoring network ~',num2str(mean(gen_tes_cen_opt(:,5)))])
     if sav == 1
          fig_nam = 'pos_pro_8';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
     end
end

% if plo == 1
%      figure(20)
%      gscatter(sol_cen(:,1),sol_cen(:,2),gen_loc_cla_opt) %,[],colors(i,:),'Filled','o')
%      xlabel('Width')
%      ylabel('Height')
%      legend('Off')
%      axis tight
%      axis on
%      xlim([1,wid])
%      ylim([1,hei])
%      hold on
%      plot(gen_tes_cen_opt(:,1),gen_tes_cen_opt(:,2),'LineStyle','None','Marker','^','MarkerSize',5,'MarkerEdgeColor','k')%,'MarkerFaceColor',colors(i,:)
%      hold off
%      if sav == 1
%           fig_nam = 'pos_pro_9';
%           print(fig_nam,'-depsc','-r750')
%           print(fig_nam,'-dpng','-r750')
%           savefig([fig_nam,'.fig'])
%      end
% end

% to_min_bes_opt = sum(sumd_pos1_opt - exp(log10(sumd_pos1_opt)).*(gen_tes_cen_opt(:,3)),2);

if plo == 1
     figure(18)
     geoplot([min(lat(:,:,1),[],'All'),min(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
     hold on
     geoplot([max(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
     hold on
     geoplot([min(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),min(lon(:,:,1),[],'All')],'k--.')
     hold on
     geoplot([min(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[max(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
     hold on
     geobasemap topographic %satellite %streets
     hold on
     %  x-y to From geographical
     [lat_3,lon_3] = intrinsicToGeographic(ras,gen_tes_cen_opt(:,1),gen_tes_cen_opt(:,2));
     geoscatter(lat_3,lon_3,75,'k','^','Filled')
     % legend({'25','','','50','','','75','','','100','',''},'Location','EastOutside')
     geobasemap topographic %satellite %streets
     geolimits([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')])
     hold on
     if sav == 1
          fig_nam = 'pos_pro_7';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
     end
end

fin_tim_pos = toc(ini_tim_pos);    % Ending time off

% Updating the variables of the process
input.ini_tim_pos = ini_tim_pos;
input.fin_tim_pos = fin_tim_pos;

% input.eva_tes_cen = eva_tes_cen;
input.gen_tes_cen = gen_tes_cen;
input.gen_tes_cen_0 = gen_tes_cen_0;
input.gen_tes_cen_opt = gen_tes_cen_opt;
input.gen_tes_cen_opt_0 = gen_tes_cen_opt_0;
% input.tot_per = tot_per;
% input.col_per_tot = col_per_tot;
% input.per_tes_cen = per_tes_cen;
% input.sol_cen_cla = sol_cen_cla;
input.per = per;
input.loc_bes = loc_bes;
input.val_bes = val_bes;
input.to_min_bes = to_min_bes;
input.to_min_0 = to_min_0;
input.to_min_bes_opt = to_min_0.*(bes_fla_0) + to_min_bes.*(bes_fla);
% input.sumd_pos1 = sumd_pos1;
% input.D_pos1 = D_pos1;
input.bes_fla_0 = bes_fla_0;
input.bes_fla = bes_fla;

input.sta_rel = sta_rel;

output = input;

% save('output_pos.mat','output');

% tower = (1:size(gen_tes_cen,1))';
% size(tower)
% location_x = gen_tes_cen(:,1);
% size(location_x)
% location_y = gen_tes_cen(:,2);
% size(location_y)
% location_lat = lat_3;
% size(location_lat)
% location_lon = lon_3;
% size(location_lon)
% summation = sumd_pos1;
% size(summation)
% percentage = tot_per;
% size(percentage)
% counting = tot_eva;
% size(counting)

% table(tower,location_x,location_y,location_lat,location_lon,percentage,counting,summation)

if sou == 1
     sound(y10,fs);
     pause(1);
     sound(y11,fs);
end

if bac == 0
     opt_loc_xy = gen_tes_cen(:,1:2);
     load('fol.mat','fol');
     if ismac
          cd([fol,'/Outputs/']);
          save(['opt_loc_xy_',num2str(bac),'.mat'],'opt_loc_xy');
          cd([fol,'/Outputs/',res_fol,'/']);
     elseif ispc
          cd([fol,'\Outputs\']);
          save(['opt_loc_xy_',num2str(bac),'.mat'],'opt_loc_xy');
          cd([fol,'\Outputs\',res_fol,'\']);
     elseif isunix
          cd([fol,'/Outputs/']);
          save(['opt_loc_xy_',num2str(bac),'.mat'],'opt_loc_xy');
          cd([fol,'/Outputs/',res_fol,'/']);
     else
          error('The code cannot be executed in this platform!');
     end
end

end

%% Functions



%Any observations or/and suggestions for improvement of this code send to
%David Matajira at this email address: david.matajira@icloud.com

%Your contribution to improving this code will be acknowledged in
%revision section in this script and in the MatLab web page of the
%File Exchange - MATLAB Central - MathWorks
