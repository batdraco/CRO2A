%% CROOA - Pre-processing
% David Matajira Rueda, B.Eng, M.Eng, D.Eng
% david.matajira-rueda@univ-reims.fr
% Reims - France
% Université de Reims Champagne-Ardenne - URCA
%
% June - 2023 - Last revision: May - 2024
% Functions: None
% Subfunctions: immask_for immask_bac immask_sco
% Required *.m-files: None
% Required *.mat-files: Process in_mas out_mas opt_loc_xy cur_tow ras fol
% Others: *.nc

% Principal Investigator: Dr. Thomas Lauvaux

function [output] = Project_Pre_Processing(tra_sel,cur_num,plo,sou,raw,bac,sav,mas_tra_sel,mai_tra_mas)

close all

%% Global variables and others
global Back colors

%% LaTex enviroment
Back      = 0;      % Back - Background color: White: 0 - Black: 1
LaTex_Script;

%% Warnings and errors
warning('off','all');

%% Engineering format
format short;

%% Data loading
if sou == 1
     load('Process.mat');
end

%% Complementary variables
mai_fol = pwd;      % Main directory of the project
ini_tim_pre = tic;  % Starting time on
tow = NaN;          %
lev = 1;            % Level

con_for = 1.00;
con_bac = 0.75;

%% To normalize
% Selecting coordinate reference system
geocrs(4326); % WGS84
projcrs(3857); % WGS 84 / Pseudo-Mercator
% profile on

%% Function conversion
% h = geoaxes
% geolimits([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')])

%% Pre-processing
if sou == 1
     sound(y1,fs);
     pause(1);
     sound(y7,fs);
end

if ismac
     % Adding the data folder to the path
     addpath(genpath([mai_fol,'/Files']));

     res_fol = datestr(now,'dd_mm_yyyy_HH-MM');
     cd([mai_fol,'/Outputs/']);

     % Creating the folder for results
     mkdir(res_fol);

     % Creating the folder for *.png files
     mkdir([mai_fol,'/Outputs/',res_fol,'/_png/']);

     % Adding the *.png extension to the files
     addpath(genpath([mai_fol,'/Outputs/',res_fol,'/_png/']));

     % Returning to the main folder
     cd([mai_fol,'/Files/_nc']);

     sta = 3;

     % Counting the number of files in the folder and detecting their names
     ele_lis = dir;
     num_ele = size(ele_lis);

     lis = dir;
     fil = ncinfo(lis(3).name);

elseif ispc
     % Adding the data folder to the path
     addpath(genpath([mai_fol,'\Files']));

     res_fol = datestr(now,'dd_mm_yyyy_HH-MM');
     cd([mai_fol,'\Outputs\']);

     % Creating the folder for results
     mkdir(res_fol);

     % Creating the folder for *.png files
     mkdir([mai_fol,'\Outputs\',res_fol,'\_png\']);

     % Adding the *.png extension to the files
     addpath(genpath([mai_fol,'\Outputs\',res_fol,'\_png\']));

     % Returning to the main folder
     cd([mai_fol,'\Files\_nc']);
     % cd('E:\wrfout_202309_v2025');

     sta = 3;

     % Counting the number of files in the folder and detecting their names
     ele_lis = ls;
     num_ele = size(ele_lis);

     lis = dir;
     fil = ncinfo(lis(3).name);

elseif isunix
     % Adding the data folder to the path
     addpath(genpath([mai_fol,'/Files']));

     res_fol = datestr(now,'dd_mm_yyyy_HH-MM');
     cd([mai_fol,'/Outputs/']);

     % Creating the folder for results
     mkdir(res_fol);

     % Creating the folder for *.png files
     mkdir([mai_fol,'/Outputs/',res_fol,'/_png/']);

     % Adding the *.png extension to the files
     addpath(genpath([mai_fol,'/Outputs/',res_fol,'/_png/']));

     % Returning to the main folder
     cd([mai_fol,'/Files/_nc']);

     sta = 3;

     % Counting the number of files in the folder and detecting their names
     ele_lis = dir;
     num_ele = size(ele_lis);

     lis = dir;
     fil = ncinfo(lis(3).name);
else
     error('The code cannot be executed in this platform!');
end

% Initializing the counter
cou = 0;

% reg = 'Y'; %input('Do you want to process the complete region? (Y/N) ','s');
reg = 'N'; %reg = input('Do you want to process the complete region? (Y/N) ','s');

for j = sta:num_ele(1)
     if ismac
          tim = ncread(ele_lis(j,:).name,'XTIME');

          tra_num = length(tra_sel);
          for k = tra_sel
               % Reading the information from the data
               tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = ncread(ele_lis(j,:).name,fil.Variables(tra_sel(k)).Name);
               % tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = gpuArray(ncread(ele_lis(j,:).name,fil.Variables(tra_sel(k)).Name));
          end

          tem_lat = ncread(ele_lis(j,:).name,'XLAT');
          tem_lon = ncread(ele_lis(j,:).name,'XLONG');

     elseif ispc
          % tim = (1:768); %GrandEst Version 2 Masked
          % tim = (1:4153); %Reims
          tim = ncread(ele_lis(j,:),'XTIME');
          % tim = ncread(ele_lis(j,:),'time'); %Global

          tra_num = length(tra_sel);
          for k = 1:tra_num
               % Reading the information from the data
               tra(:,:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = ncread(ele_lis(j,:),fil.Variables(tra_sel(k)).Name);
               % tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = gpuArray(ncread(ele_lis(j,:),fil.Variables(tra_sel(k)).Name));
          end

          tem_lat = ncread(ele_lis(j,:),'XLAT');
          tem_lon = ncread(ele_lis(j,:),'XLONG');

          % tem_lat = ncread(ele_lis(j,:),'latitude'); %Global
          % tem_lon = ncread(ele_lis(j,:),'longitude'); %Global

     elseif isunix
          tim = ncread(ele_lis(j,:).name,'XTIME');

          tra_num = length(tra_sel);
          for k = tra_sel
               % Reading the information from the data
               tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = ncread(ele_lis(j,:).name,fil.Variables(tra_sel(k)).Name);
               % tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = gpuArray(ncread(ele_lis(j,:).name,fil.Variables(tra_sel(k)).Name));
          end

          tem_lat = ncread(ele_lis(j,:).name,'XLAT');
          tem_lon = ncread(ele_lis(j,:).name,'XLONG');

     else
          error('The code cannot be executed in this platform!');
     end

     % tra = flipud(tra);

     % tra(tra < 0) = 0;
     % tra = log(tra);

     % tra = gather(tra);

     %% For North_US - East_China - North_India - South_America - West_EU
     % for i = 1:size(tra,4)
     %      tra(:,:,1,i) = rot90(flipud(tra(:,:,5*lev,i)),2);
     % end
     %%

     if size(tem_lat,2) == 1 && size(tem_lon,2) == 1
          lat(:,:) = repmat(tem_lat,1,size(tem_lon,1));
          lon(:,:) = repmat(tem_lon',size(tem_lat,1),1);
     else
          lat = tem_lat(:,:,1);
          lon = tem_lon(:,:,1);
     end

     clear('tem_lat','tem_lon')

     % lev = ncread(ele_lis(j,:),'level');

     tra_siz = size(tra);

     % Creating the reference raster postings to geographic coordinates
     ras = georefpostings([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')],[tra_siz(2) tra_siz(1)],'ColumnsStartFrom','South');

     % Creating the reference 2-D image to world coordinates
     RAS = imref2d([tra_siz(2) tra_siz(1)]);

     % Calling the reference raster postings to geographic coordinates (If it already exists, please comment the previous line, this can reduce the processing time)
     % load('ras.mat');

     if reg == 'N' && j == num_ele(1)
          if sou == 1
               sound(y8,fs);
          end

          figure(1)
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

          % sub_reg(1,1) = input('What is the minimal latitude of the sub-region? ');
          % sub_reg(2,1) = input('What is the maximal latitude of the sub-region? ');
          % sub_reg(1,2) = input('What is the minimal longitude of the sub-region? ');
          % sub_reg(2,2) = input('What is the maximal longitude of the sub-region? ');

          % geoplot([sub_reg(1,1),sub_reg(1,1)],[sub_reg(1,2),sub_reg(2,2)],'r--.')
          % hold on
          % geoplot([sub_reg(2,1),sub_reg(2,1)],[sub_reg(1,2),sub_reg(2,2)],'r--.')
          % hold on
          % geoplot([sub_reg(1,1),sub_reg(2,1)],[sub_reg(1,2),sub_reg(1,2)],'r--.')
          % hold on
          % geoplot([sub_reg(1,1),sub_reg(2,1)],[sub_reg(2,2),sub_reg(2,2)],'r--.')
          % hold on
          % geobasemap topographic %satellite %streets
          % hold off

          % figure(2)
          % geoplot([sub_reg(1,1),sub_reg(1,1)],[sub_reg(1,2),sub_reg(2,2)],'k--.')
          % hold on
          % geoplot([sub_reg(2,1),sub_reg(2,1)],[sub_reg(1,2),sub_reg(2,2)],'k--.')
          % hold on
          % geoplot([sub_reg(1,1),sub_reg(2,1)],[sub_reg(1,2),sub_reg(1,2)],'k--.')
          % hold on
          % geoplot([sub_reg(1,1),sub_reg(2,1)],[sub_reg(2,2),sub_reg(2,2)],'k--.')
          % hold on
          % geobasemap topographic %satellite %streets
          % hold on

          % sub_reg(1,1) = 49.1987; % Reims Yathin
          % sub_reg(2,1) = 49.2989;
          % sub_reg(1,2) = 3.9898;
          % sub_reg(2,2) = 4.1209;

          sub_reg(1,1) = 48.7516;
          sub_reg(2,1) = 48.9802;
          sub_reg(1,2) = 2.1590;
          sub_reg(2,2) = 2.5070;

          % From geographical to x-y
          [loc_lon,loc_lat] = geographicToIntrinsic(ras,sub_reg(:,1),sub_reg(:,2));

          [loc_lat,loc_lon,] = worldToSubscript(RAS,loc_lon,loc_lat);

          % loc_lat = round(sort(loc_lat,'Ascend'),0);
          % loc_lon = round(sort(loc_lon,'Ascend'),0);

          tra = tra(loc_lon(1):loc_lon(2),loc_lat(1):loc_lat(2),:,:);

          lat = lat(loc_lon(1):loc_lon(2),loc_lat(1):loc_lat(2));
          lon = lon(loc_lon(1):loc_lon(2),loc_lat(1):loc_lat(2));

          tra_siz = size(tra);

          ras = georefpostings([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')],[tra_siz(2) tra_siz(1)]);

          figure(2)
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

          clf(1);
          clf(2);
     end

     cou = tra_siz(end);
end

clear fil
clear lis

% cou = 10

tem = pwd;

% % Creating the mask to avoid water bodies or others (Foreground and background analysis)
% if ismac && raw == 0
%      % Change current folder to tests folder in MAC OS
%      cd([mai_fol,'/Inputs/']);
%      mas_cre(lat,lon,tra_siz);
% elseif ispc && raw == 0
%      % Change current folder to tests folder in WINDOWS OS
%      cd([mai_fol,'\Inputs\']);
%      mas_cre(lat,lon,tra_siz);
% elseif isunix && raw == 0
%      % Change current folder to tests folder in LINUX OS
%      cd([mai_fol,'/Inputs/']);
%      mas_cre(lat,lon,tra_siz);
% else
%      error('The code cannot be executed in this platform!');
% end

cd(tem);

if cur_num ~= 0 && bac == 0

     if sou == 1
          sound(y8,fs);
     end

     load('cur_tow.mat','cur_tow');
     % Checking if current tower(s) is(are) inside the region to be analyzed
     cur_tow(isbetween(cur_tow(:,1),min(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All'),'closed') == 0,:) = NaN;
     cur_tow(isbetween(cur_tow(:,2),min(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All'),'closed') == 0,:) = NaN;

     cur_tow(isnan(cur_tow(:,1)),:) = [];

     % Checking if current tower(s) is(are) inside the masked region to be analyzed
     load('out_mas.mat');
     mas = flipud(out_mas');
     mas_tow = single(zeros(size(mas)));
     [loc_cur(:,2),loc_cur(:,1)] = geographicToIntrinsic(ras,cur_tow(:,1),cur_tow(:,2));
     [loc_cur(:,1),loc_cur(:,2)] = worldToSubscript(RAS,loc_cur(:,2),loc_cur(:,1));
     loc_cur = [loc_cur,(1:size(loc_cur,1))'];
     % loc_cur = [round(loc_cur,0),(1:size(loc_cur,1))'];
     for i = 1:size(loc_cur,1)
          mas_tow(loc_cur(i,1),loc_cur(i,2)) = 1;
     end
     mas_tow = flipud(mas_tow);
     log_mas = single(and(imcomplement(mas),mas_tow));
     [out_tow(:,1),out_tow(:,2)] = find(flipud(log_mas) == 1);

     for i = 1:size(out_tow,1)
          x = loc_cur(:,1:2) == out_tow(i,:);
          loc_cur(and(x(:,1),x(:,2)),:) = [];
     end

     cur_tow = cur_tow(loc_cur(:,3),:);
     cur_num = size(cur_tow,1);
     for i = 1:cur_num
          geoplot([cur_tow(i,1)],[cur_tow(i,2)],'r^')
          hold on
          geobasemap topographic %satellite %streets
     end
     hold off

     % From geographical to x-y
     [loc_lon_cur,loc_lat_cur] = geographicToIntrinsic(ras,cur_tow(:,1),cur_tow(:,2));
     [loc_lat_cur,loc_lon_cur] = worldToSubscript(RAS,loc_lon_cur,loc_lat_cur);

     % tow = [round(loc_lat_cur,0),round(loc_lon_cur,0)];
     % tow = [round(loc_lon_cur,0),round(loc_lat_cur,0)];
     tow = [loc_lon_cur,loc_lat_cur];
else
     disp('The process will continue without considering the current network!');
end

if ismac
     % Change current folder to tests folder in MAC OS
     cd([mai_fol,'/Outputs/',res_fol,'/']);
elseif ispc
     % Change current folder to tests folder in WINDOWS OS
     cd([mai_fol,'\Outputs\',res_fol,'\']);
elseif isunix
     % Change current folder to tests folder in LINUX OS
     cd([mai_fol,'/Outputs/',res_fol,'/']);
else
     error('The code cannot be executed in this platform!');
end

%% Plotting
if plo == 1
     figure(1)
     geoplot([min(lat(:,:,1),[],'All'),min(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
     hold on
     geoplot([max(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
     hold on
     geoplot([min(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),min(lon(:,:,1),[],'All')],'k--.')
     hold on
     geoplot([min(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[max(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
     hold on
     geobasemap topographic %satellite %streets
     hold off
     if sav == 1
          fig_nam = 'pre_pro_1';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
          clf(1)
     end
end

if plo == 1
     figure(1)
     for i = 1:cou
          % pcolor(tra(:,:,i)')
          pcolor(tra(:,:,lev,i)')
          % pcolor(tra(:,:,lev,i))
          xlabel('Longitude')
          ylabel('Latitude')
          axis tight
          axis on
          colormap('Jet')
          colorbar
          pause(1/100)
     end
     if sav == 1
          fig_nam = 'pre_pro_2';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
          clf(1)
     end
end

if plo == 1
     for i = 1:cou
          figure(1)
          % surfc(tra(:,:,i)')
          surfc(tra(:,:,lev,i)')
          % surfc(tra(:,:,lev,i))
          view(45,45)
          xlabel('Longitude')
          ylabel('Latitude')
          axis tight
          axis on
          colormap('Jet')
          colorbar
          pause(1/100)
     end
     if sav == 1
          fig_nam = 'pre_pro_3';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
          clf(1)
     end
end

if plo == 1
     for i = 1:cou
          figure(1)
          % contour(tra(:,:,i)','ShowText','On')
          contour(tra(:,:,lev,i)','ShowText','On')
          % contour(tra(:,:,lev,i),'ShowText','On')
          % view(45,45)
          xlabel('Longitude')
          ylabel('Latitude')
          axis tight
          axis on
          colormap('Jet')
          colorbar
          pause(1/100)
     end
     if sav == 1
          fig_nam = 'pre_pro_4';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
          clf(1)
     end
end

%% To be operated


%%
ind_ele = repmat(1:tra_num,tra_num*numel(tim));
ind_ele = ind_ele(:);
%      v = VideoWriter('data_mat2gray.avi')
%      open(v)
for i = 1:cou
     % Converting data-sets to gray-scale images
     % ima_ref = mat2gray(tra(:,:,i)');
     ima_ref = mat2gray(tra(:,:,lev,i)');
     % ima_ref = mat2gray(tra(:,:,lev,i));
     [hei,wid] = size(ima_ref);
     if plo == 1
          figure(1)
          imagesc(flipud(ima_ref))
          colormap('Gray')
          colorbar
          xlabel('Width')
          ylabel('Height')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          % hold on
          % %                frame = getframe(gcf);
          % %                writeVideo(v,frame)
          if sav == 1
               fig_nam = 'pre_pro_5_opc';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
               clf(1)
          end
     end
     %           hold off

     if ismac
          cd([mai_fol,'/Outputs/',res_fol,'/_png/']);
          % Converting the data into images
          imwrite(ima_ref,['ima_',num2str(ind_ele(i)),'_',num2str(i),'.png']);
     elseif ispc
          cd([mai_fol,'\Outputs\',res_fol,'\_png\']);
          % Converting the data into images
          imwrite(ima_ref,['ima_',num2str(ind_ele(i)),'_',num2str(i),'.png']);
     elseif isunix
          cd([mai_fol,'/Outputs/',res_fol,'/_png/']);
          % Converting the data into images
          imwrite(ima_ref,['ima_',num2str(ind_ele(i)),'_',num2str(i),'.png']);
     else
          error('The code cannot be executed in this platform!');
     end
end

if ismac
     cd([mai_fol,'/Outputs/']);
     % close(v)

     % Defining the datastore for images
     dat_ima = datastore([mai_fol,'/Outputs/',res_fol,'/_png/*.png']);
     cd([mai_fol,'/Outputs/',res_fol,'/']);
elseif ispc
     cd([mai_fol,'\Outputs\']);
     % close(v)

     % Defining the datastore for images
     dat_ima = datastore([mai_fol,'\Outputs\',res_fol,'\_png\*.png']);
     cd([mai_fol,'\Outputs\',res_fol,'\']);
elseif isunix
     cd([mai_fol,'/Outputs/']);
     % close(v)

     % Defining the datastore for images
     dat_ima = datastore([mai_fol,'/Outputs/',res_fol,'/_png/*.png']);
     cd([mai_fol,'/Outputs/',res_fol,'/']);
end

% if bac == 5
%     % Transforming the datastore to adjust the contrast of the images
%     his_ima = transform(dat_ima,@(x) histeq(x));
%     if plo == 1
%         %      v = VideoWriter('data_histeq.avi')
%         %      open(v)
%         for i = 1:cou
%             figure(1)
%             tem_his_ima = read(his_ima);
%             imagesc(flipud(tem_his_ima))
%             colormap('Gray')
%             xlabel('Width')
%             ylabel('Height')
%             axis tight
%             axis on
%             xlim([1,wid])
%             ylim([1,hei])
%             % %           frame = getframe(gcf);
%             % %           writeVideo(v,frame)
%         end
%
%         if sav == 1
%             fig_nam = 'pre_pro_6';
%             print(fig_nam,'-depsc','-r750')
%             print(fig_nam,'-dpng','-r750')
%             savefig([fig_nam,'.fig'])
%             clf(1)
%         end
%         %      close(v)
%     end
% end

% Transforming the datastore to adjust the contrast of the images
if bac == 1
     con_ima = transform(dat_ima,@(x) imadjust(x,[],[],con_bac)); %0.75
     % con_ima = transform(his_ima,@(x) imadjust(x,[],[],con_bac)); %0.75
else
     con_ima = transform(dat_ima,@(x) imadjust(x,[],[],con_for)); %1.75
end

if plo == 1
     %      v = VideoWriter('data_imadjust.avi')
     %      open(v)
     for i = 1:cou
          figure(1)
          tem_con_ima = read(con_ima);
          imagesc(flipud(tem_con_ima))
          colormap('Gray')
          xlabel('Width')
          ylabel('Height')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          % %           frame = getframe(gcf);
          % %           writeVideo(v,frame)
     end

     if sav == 1
          fig_nam = 'pre_pro_7';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
          clf(1)
     end
     %      close(v)
end

% Transforming the datastore to binarize the images
% bin_ima = transform(his_ima,@imbinarize);
bin_ima = transform(con_ima,@imbinarize);

if bac == 1
     bin_ima = transform(bin_ima,@imcomplement);
end

if plo == 1
     %      v = VideoWriter('data_imbinarize.avi')
     %      open(v)
     for i = 1:cou
          figure(1)
          tem_bin_ima = read(bin_ima);
          imagesc(flipud(tem_bin_ima))
          alt_col = [0 0 0; 1 1 1];
          colormap(alt_col)
          xlabel('Width')
          ylabel('Height')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          % %           frame = getframe(gcf);
          % %           writeVideo(v,frame)
     end

     if sav == 1
          fig_nam = 'pre_pro_8';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
          clf(1)
     end
     %      close(v)
end

% Calling the mask to avoid water bodies or others (Foreground and background analysis)
if raw == 0

     load('out_mas.mat');
     mas = flipud(out_mas');
     if plo == 1
          figure(3)
          imshow(mas)
     end

     mas = mat2gray(mas);
     if plo == 1
          figure(3)
          imshow(mas)
     end

     mas = histeq(mas);
     if plo == 1
          figure(3)
          imshow(mas)
     end

     % mas = imadjust(mas,[],[],1.5);
     mas = imbinarize(mas);
     if plo == 1
          figure(3)
          imshow(mas)
     end

     mas = imresize(mas,[hei,wid]);
     if plo == 1
          figure(3)
          imshow(mas)
     end

     imwrite(mas,'mas.png');

     mas = imread('mas.png');

     if sav == 1
          fig_nam = 'pre_pro_9';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
          clf(3)
     end

     %%
     copy_of_bin_ima = bin_ima;
     reset(copy_of_bin_ima)

     % Transforming the datastore to mask the images
     bin_ima = transform(bin_ima,@(x) immask_for(x));

     if bac == 0

          bac_bin_ima = bin_ima;

          if ismac
               cd([mai_fol,'/Outputs/']);
               save('bac_bin_ima.mat','bac_bin_ima')
               cd([mai_fol,'/Outputs/',res_fol,'/']);
          elseif ispc
               cd([mai_fol,'\Outputs\']);
               save('bac_bin_ima.mat','bac_bin_ima')
               cd([mai_fol,'\Outputs\',res_fol,'\']);
          elseif isunix
               cd([mai_fol,'/Outputs/']);
               save('bac_bin_ima.mat','bac_bin_ima')
               cd([mai_fol,'/Outputs/',res_fol,'/']);
          else
               error('The code cannot be executed in this platform!');
          end

     end

     if plo == 1
          %      v = VideoWriter('data_immask.avi')
          %      open(v)
          for i = 1:cou
               figure(1)
               tem_mas_ima = read(bin_ima);
               tem_copy_of_bin_ima = read(copy_of_bin_ima);
               montage({mas,flipud(tem_copy_of_bin_ima),flipud(tem_mas_ima)},'Size',[1,3])
               % %           frame = getframe(gcf);
               % %           writeVideo(v,frame)
          end

          if sav == 1
               fig_nam = 'pre_pro_10';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
               clf(1)
          end
          %      close(v)
          % clear('lat_raw','lon_raw');
     end
else
     bac_bin_ima = [];
end

% Creating the background mask to avoid optimal locations or others (Background analysis)
if bac == 1
     % Transforming the datastore to mask the images
     bac_mas = true(wid,hei);

     if ismac
          cd([mai_fol,'/Outputs/']);
     elseif ispc
          cd([mai_fol,'\Outputs\']);
     elseif isunix
          cd([mai_fol,'/Outputs/']);
     else
          error('The code cannot be executed in this platform!');
     end

     load('opt_loc_xy_0.mat');

     if ismac
          cd([mai_fol,'/Outputs/',res_fol,'/']);
     elseif ispc
          cd([mai_fol,'\Outputs\',res_fol,'\']);
     elseif isunix
          cd([mai_fol,'/Outputs/',res_fol,'/']);
     else
          error('The code cannot be executed in this platform!');
     end
     % opt_loc_xy = fliplr(opt_loc_xy);
     for i = 1:size(opt_loc_xy,1)
          bac_mas(opt_loc_xy(i,1)-1:opt_loc_xy(i,1)+1,opt_loc_xy(i,2)-1:opt_loc_xy(i,2)+1) = 0;
     end

     bac_mas = flipud(bac_mas');
     imwrite(bac_mas,'bac_mas.png');

     if plo == 1
          figure(3)
          imshow(bac_mas)
          if sav == 1
               fig_nam = 'pre_pro_11';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
               clf(3)
          end
     end

     bac_mas = imread('bac_mas.png');

     %%
     copy_of_bin_ima = bin_ima;
     reset(copy_of_bin_ima)

     % inv_bin_ima = transform(bin_ima,@(x) imcomplement(x));

     % Transforming the datastore to mask the images
     bin_ima = transform(bin_ima,@(x) immask_bac(x));
     if plo == 1
          %      v = VideoWriter('data_immask_bac.avi')
          %      open(v)
          for i = 1:cou
               figure(1)
               tem_bac_mas_ima = read(bin_ima);
               tem_copy_of_bin_ima = read(copy_of_bin_ima);
               montage({bac_mas,imcomplement(flipud(tem_copy_of_bin_ima)),flipud(tem_bac_mas_ima)},'Size',[1,3])
               % %           frame = getframe(gcf);
               % %           writeVideo(v,frame)
          end

          if sav == 1
               fig_nam = 'pre_pro_12';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
               clf(3)
          end

          %      close(v)

     end
end

%% Especial mask application
% Calling the especial mask to avoid a specific tracer (Foreground and background analysis)
if mas_tra_sel ~= 0 && bac == 0

     tem_pla = pwd;
     bin_ima_mas = Especial_Function(mas_tra_sel,0,0,0,0,0);
     cd(tem_pla);
     reset(bin_ima_mas)

     copy_of_bin_ima = bin_ima;
     reset(copy_of_bin_ima)

     % Transforming the datastore to mask the images
     bin_ima = transform(bin_ima,bin_ima_mas,@(x,y) immask_especial(x,y));

     % % % if bac == 0
     % % %
     % % %      bac_bin_ima = bin_ima;
     % % %
     % % %      if ismac
     % % %           cd([mai_fol,'/Outputs/']);
     % % %           save('bac_bin_ima.mat','bac_bin_ima')
     % % %           cd([mai_fol,'/Outputs/',res_fol,'/']);
     % % %      elseif ispc
     % % %           cd([mai_fol,'\Outputs\']);
     % % %           save('bac_bin_ima.mat','bac_bin_ima')
     % % %           cd([mai_fol,'\Outputs\',res_fol,'\']);
     % % %      elseif isunix
     % % %           cd([mai_fol,'/Outputs/']);
     % % %           save('bac_bin_ima.mat','bac_bin_ima')
     % % %           cd([mai_fol,'/Outputs/',res_fol,'/']);
     % % %      else
     % % %           error('The code cannot be executed in this platform!');
     % % %      end
     % % %
     % % % end

     reset(bin_ima_mas)
     reset(copy_of_bin_ima)
     reset(bin_ima)

     if plo == 1
          %      v = VideoWriter('data_immask.avi')
          %      open(v)
          for i = 1:cou
               figure(1)
               tem_mas = read(bin_ima_mas);
               tem_copy_of_bin_ima = read(copy_of_bin_ima);
               tem_mas_ima = read(bin_ima);
               montage({flipud(tem_mas),flipud(tem_copy_of_bin_ima),flipud(tem_mas_ima)},'Size',[1,3])
               % %           frame = getframe(gcf);
               % %           writeVideo(v,frame)
          end

          if sav == 1
               fig_nam = 'pre_pro_13';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
               clf(1)
          end
          %      close(v)
          % clear('lat_raw','lon_raw');
     end
else
     bin_ima_mas = [];
end

%%

% Checking the appropriate image pre-processing
if plo == 1
     reset(bin_ima);
     for i = 1:cou
          figure(100)
          imagesc(flipud(read(bin_ima)))
          colormap('Gray')
     end
end

if plo == 1
     if sav == 1
          fig_nam = 'pre_pro_13';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
          clf(1)
     end
end

reset(bin_ima);
tot_bin_ima = zeros(hei,wid);

% Overlapping all the images of the datastore
for i = 1:cou
     tot_bin_ima = tot_bin_ima + read(bin_ima);
end

% Scoring each pixel according to the concentration presence
for i = 1:size(tot_bin_ima,2)
     for j = 1:size(tot_bin_ima,1)
          sco(j,i) = tot_bin_ima(j,i);
     end
end

% Defining a general view of the concentrations per pixel
if plo == 0
     x = repmat(1:size(tot_bin_ima,2),size(tot_bin_ima,1),1);
     x = x(:);
     y = repmat((1:size(tot_bin_ima,1))',1,size(tot_bin_ima,2));
     y = y(:);
     y = flipud(y);
     z = (100/cou).*sco(:);

     close all

     figure(4)
     tab_bin_ima = table(x,y,z);
     heatmap(tab_bin_ima,'x','y','ColorVariable','z','XLabel','Width','YLabel','Height','Title',' ')
     colormap('Jet')

     Ax = gca;
     Ax.XDisplayLabels = nan(size(Ax.XDisplayData));
     Ax.YDisplayLabels = nan(size(Ax.YDisplayData));

     fig_nam = 'sco';
     print(fig_nam,'-depsc','-r750')
     print(fig_nam,'-dpng','-r750')
     savefig([fig_nam,'.fig'])
end

% Creating the mask to avoid foreground tracer (Background analysis)
if mai_tra_mas == 0

    sco_mas = flipud(sco);
    if plo == 1
        figure(3)
        imshow(sco_mas)
    end

    sco_mas = mat2gray(sco_mas);
    if plo == 1
        figure(3)
        imshow(sco_mas)
    end

    % mas = histeq(mas);
    sco_mas = imadjust(sco_mas,[],[],1.0);
    if plo == 1
        figure(3)
        imshow(sco_mas)
    end

    sco_mas = imbinarize(sco_mas);
    if plo == 1
        figure(3)
        imshow(sco_mas)
    end

    % mas = imresize(mas,[hei,wid]);
    % if plo == 1
    %     figure(3)
    %     imshow(mas)
    % end

    tem = pwd;
    load('fol.mat','fol');
    if ismac
        cd([fol,'/Outputs/']);
        imwrite(sco_mas,'sco_mas.png');
        % sco_mas = imread('sco_mas.png');
    elseif ispc
        cd([fol,'\Outputs\']);
        imwrite(sco_mas,'sco_mas.png');
        % sco_mas = imread('sco_mas.png');
    elseif isunix
        cd([fol,'/Outputs/']);
        imwrite(sco_mas,'sco_mas.png');
        % sco_mas = imread('sco_mas.png');
    else
        error('The code cannot be executed in this platform!');
    end
    cd(tem);

    if sav == 1
        fig_nam = 'pre_pro_14';
        print(fig_nam,'-depsc','-r750')
        print(fig_nam,'-dpng','-r750')
        savefig([fig_nam,'.fig'])
        clf(3)
    end
end

% Calling the mask to avoid foreground tracer (Background analysis)
if mai_tra_mas == 1

    sco_mas = imread('sco_mas.png');

    copy_of_bin_ima = bin_ima;
    reset(copy_of_bin_ima)

    % Transforming the datastore to mask the images
    bin_ima = transform(bin_ima,@(x) immask_sco(x));

    % if bac == 0
    %
    %     bac_bin_ima = bin_ima;
    %
    %     if ismac
    %         cd([mai_fol,'/Outputs/']);
    %         save('bac_bin_ima.mat','bac_bin_ima')
    %         cd([mai_fol,'/Outputs/',res_fol,'/']);
    %     elseif ispc
    %         cd([mai_fol,'\Outputs\']);
    %         save('bac_bin_ima.mat','bac_bin_ima')
    %         cd([mai_fol,'\Outputs\',res_fol,'\']);
    %     elseif isunix
    %         cd([mai_fol,'/Outputs/']);
    %         save('bac_bin_ima.mat','bac_bin_ima')
    %         cd([mai_fol,'/Outputs/',res_fol,'/']);
    %     else
    %         error('The code cannot be executed in this platform!');
    %     end
    %
    % end

    if plo == 1
        %      v = VideoWriter('data_sco_immask.avi')
        %      open(v)
        for i = 1:cou
            figure(1)
            tem_mas_ima = read(bin_ima);
            tem_copy_of_bin_ima = read(copy_of_bin_ima);
            montage({imcomplement(sco_mas),flipud(tem_copy_of_bin_ima),flipud(tem_mas_ima)},'Size',[1,3])
            % %           frame = getframe(gcf);
            % %           writeVideo(v,frame)
        end

        if sav == 1
            fig_nam = 'pre_pro_15';
            print(fig_nam,'-depsc','-r750')
            print(fig_nam,'-dpng','-r750')
            savefig([fig_nam,'.fig'])
            clf(1)
        end
        %      close(v)
    end
else
    % % % bac_bin_ima = [];
end

% Defining the geographical region of interest

fin_tim_pre = toc(ini_tim_pre);    % Ending time off

if bac == 0
     output = struct('plo',plo,'sav',sav,'bac',bac,'ras',ras,'RAS',RAS,'tow',tow,'con_for',con_for,'con_bac',con_bac,'cou',cou,'hei',hei,'wid',wid,'lat',lat,'lon',lon,'sou',sou,'bin_ima',bin_ima,'ini_tim_pre',ini_tim_pre,'fin_tim_pre',fin_tim_pre,'sel_dis','sqeuclidean','dis','off','max_ite',100,'max_rep',1,'sco',sco,'res_fol',res_fol,'bac_bin_ima',bac_bin_ima);
else
     output = struct('plo',plo,'sav',sav,'bac',bac,'ras',ras,'RAS',RAS,'tow',tow,'con_for',con_for,'con_bac',con_bac,'cou',cou,'hei',hei,'wid',wid,'lat',lat,'lon',lon,'sou',sou,'bin_ima',bin_ima,'ini_tim_pre',ini_tim_pre,'fin_tim_pre',fin_tim_pre,'sel_dis','sqeuclidean','dis','off','max_ite',100,'max_rep',1,'sco',sco,'res_fol',res_fol);
end

% save('output_pre.mat','output');

if sou == 1
     sound(y7,fs);
     pause(1);
     sound(y10,fs);
end
% profile viewer
% profile info
end

%% Functions

function [out] = immask_for(in)
mas = imread('mas.png');
in = flipud(in);
out = and(mas,in);
out = flipud(out);
end

function [out] = immask_bac(in)
bac_mas = imread('bac_mas.png');
in = flipud(in);
in = imcomplement(in);
out = and(bac_mas,in);
out = flipud(out);
end

function [out] = immask_especial(in,mas)
mas = flipud(mas);
in = flipud(in);
out = and(mas,in);
out = flipud(out);
end

function [out] = immask_sco(in)
mas = imread('sco_mas.png');
in = flipud(in);
out = and(imcomplement(mas),in);
out = flipud(out);
end

function [out_mas] = mas_cre(lat,lon,tra_siz)

mas = ncread('Glo_Mas.nc','lsm');
mas = mas';

mas_lat = ncread('Glo_Mas.nc','latitude');
mas_lon = ncread('Glo_Mas.nc','longitude');

[ori_min_lat,ori_max_lat] = bounds(lat,'All');
[ori_min_lon,ori_max_lon] = bounds(lon,'All');

if sum([ori_min_lon,ori_max_lon] < 0)
     mas_lon = mas_lon -180;
end

mas_ras = imref2d([size(mas,1), size(mas,2)]);
mas_ras.XWorldLimits = [min(mas_lon,[],'All'), max(mas_lon,[],'All')];
mas_ras.YWorldLimits = [min(mas_lat,[],'All'), max(mas_lat,[],'All')];

% [ori_min_lat,ori_max_lat] = bounds(lat,'All')
% [ori_min_lon,ori_max_lon] = bounds(lon,'All')

[loc_lat(:,1),loc_lon(:,1)] = worldToSubscript(mas_ras,ori_min_lon,ori_min_lat);
[loc_lat(:,2),loc_lon(:,2)] = worldToSubscript(mas_ras,ori_max_lon,ori_max_lat);

loc_lat = sort(size(mas,1) - loc_lat + 1,'Ascend');
loc_lon = sort(loc_lon,'Ascend');

out_mas = mas(loc_lat(1):loc_lat(2),loc_lon(1):loc_lon(2));
out_mas = imresize(out_mas,[tra_siz(2),tra_siz(1)]);
out_mas = fliplr(imbinarize(out_mas'));

save('out_mas.mat','out_mas');

end

%Any observations or/and suggestions for improvement of this code send to
%David Matajira at this email address: david.matajira@icloud.com

%Your contribution to improving this code will be acknowledged in
%revision section in this script and in the MatLab web page of the
%File Exchange - MATLAB Central - MathWorks
