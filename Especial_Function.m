%% CROOA - Especial Function
% David Matajira Rueda, B.Eng, M.Eng, D.Eng
% david.matajira-rueda@univ-reims.fr
% Reims - France
% Université de Reims Champagne-Ardenne - URCA
%
% June - 2023 - Last revision: May - 2024
% Functions: None
% Subfunctions: immask_for_with_complete_map immask_bac_with_complete_map
% Required *.m-files: None
% Required *.mat-files: Process in_mas out_mas opt_loc_xy cur_tow ras fol
% Others: *.nc

% Principal Investigator: Dr. Thomas Lauvaux

function [output] = Especial_Function(mas_tra_sel,plo,sou,raw,bac,sav)

pause(5)
close all

%% Global variables and others
global Back colors

%% LaTex enviroment
Back = 0;      % Back - Background color: White: 0 - Black: 1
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
% mai_fol = pwd;      % Main directory of the project
load('fol.mat','fol');
mai_fol = fol;      % Main directory of the project
% ini_tim_pre = tic;  % Starting time on
% tow = NaN;          %
% lev = 1;            % Level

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

    res_fol = 'Especial';%datestr(now,'dd_mm_yyyy_HH-MM');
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

    res_fol = 'Especial';%datestr(now,'dd_mm_yyyy_HH-MM');
    cd([mai_fol,'\Outputs\']);

    % Creating the folder for results
    mkdir(res_fol);

    % Creating the folder for *.png files
    mkdir([mai_fol,'\Outputs\',res_fol,'\_png\']);

    % Adding the *.png extension to the files
    addpath(genpath([mai_fol,'\Outputs\',res_fol,'\_png\']));

    % Returning to the main folder
    cd([mai_fol,'\Files\_nc']);

    sta = 3;

    % Counting the number of files in the folder and detecting their names
    ele_lis = ls;
    num_ele = size(ele_lis);

    lis = dir;
    fil = ncinfo(lis(3).name);

elseif isunix
    % Adding the data folder to the path
    addpath(genpath([mai_fol,'/Files']));

    res_fol = 'Especial';%datestr(now,'dd_mm_yyyy_HH-MM');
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

reg = 'Y'; %input('Do you want to process the complete region? (Y/N) ','s');
% reg = 'N'; %input('Do you want to process the complete region? (Y/N) ','s');

for j = sta:num_ele(1)
    if ismac
        tim = ncread(ele_lis(j,:).name,'XTIME');

        tra_num = length(mas_tra_sel);
        for k = mas_tra_sel
            % Reading the information from the data
            tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = ncread(ele_lis(j,:).name,fil.Variables(mas_tra_sel(k)).Name);
            % tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = gpuArray(ncread(ele_lis(j,:).name,fil.Variables(mas_tra_sel(k)).Name));
        end

        tem_lat = ncread(ele_lis(j,:).name,'XLAT');
        tem_lon = ncread(ele_lis(j,:).name,'XLONG');

    elseif ispc
        tim = (1:768);
        % tim = ncread(ele_lis(j,:),'XTIME');

        tra_num = length(mas_tra_sel);
        for k = 1:tra_num
            % Reading the information from the data
            tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = ncread(ele_lis(j,:),fil.Variables(mas_tra_sel(k)).Name);
            % tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = gpuArray(ncread(ele_lis(j,:),fil.Variables(mas_tra_sel(k)).Name));
        end

        tem_lat = ncread(ele_lis(j,:),'XLAT');
        tem_lon = ncread(ele_lis(j,:),'XLONG');

    elseif isunix
        tim = ncread(ele_lis(j,:).name,'XTIME');

        tra_num = length(mas_tra_sel);
        for k = mas_tra_sel
            % Reading the information from the data
            tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = ncread(ele_lis(j,:).name,fil.Variables(mas_tra_sel(k)).Name);
            % tra(:,:,(num_ele(1) - 3)*cou + numel(tim)*(k-1) + 1:(num_ele(1) - 3)*cou + numel(tim)*k) = gpuArray(ncread(ele_lis(j,:).name,fil.Variables(mas_tra_sel(k)).Name));
        end

        tem_lat = ncread(ele_lis(j,:).name,'XLAT');
        tem_lon = ncread(ele_lis(j,:).name,'XLONG');

    else
        error('The code cannot be executed in this platform!');
    end

    % tra = gather(tra);

    % tra(tra < 0) = 0;
    % tra = log(tra);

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

    % Calling the reference raster postings to geographic coordinates (If it already exists, please comment the previous line, this can reduce the processing time)
    % load('ras.mat');

    if reg == 'N' && j == num_ele(1)
        if sou == 1
            sound(y8,fs);
        end

        figure(1000)
        % geoplot([min(lat(:,:,1),[],'All'),min(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
        % hold on
        % geoplot([max(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
        % hold on
        % geoplot([min(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),min(lon(:,:,1),[],'All')],'k--.')
        % hold on
        % geoplot([min(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[max(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
        % hold on
        % geobasemap topographic %satellite %streets
        % hold on

        % disp('Please select the sub-region to be analyzed: ')
        % sub_reg = ginput(2)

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

        % sub_reg(1,1) = 49.1987;
        % sub_reg(2,1) = 49.2989;
        % sub_reg(1,2) = 3.9898;
        % sub_reg(2,2) = 4.1209;

        % From geographical to x-y
        [loc_lon,loc_lat] = geographicToIntrinsic(ras,sub_reg(:,1),sub_reg(:,2));

        loc_lat = round(sort(loc_lat,'Ascend'),0);
        loc_lon = round(sort(loc_lon,'Ascend'),0);

        tra = tra(loc_lon(1):loc_lon(2),loc_lat(1):loc_lat(2),:,:);

        lat = lat(loc_lon(1):loc_lon(2),loc_lat(1):loc_lat(2));
        lon = lon(loc_lon(1):loc_lon(2),loc_lat(1):loc_lat(2));

        tra_siz = size(tra);

        ras = georefpostings([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')],[tra_siz(2) tra_siz(1)]);

        % delete(1);
        % delete(2);
    end

    cou = tra_siz(end);
end

% cou = 50

cd([mai_fol,'/Outputs/',res_fol,'/']);

%% Plotting
% if plo == 1
%      figure(1000)
%      geoplot([min(lat(:,:,1),[],'All'),min(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
%      hold on
%      geoplot([max(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
%      hold on
%      geoplot([min(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[min(lon(:,:,1),[],'All'),min(lon(:,:,1),[],'All')],'k--.')
%      hold on
%      geoplot([min(lat(:,:,1),[],'All'),max(lat(:,:,1),[],'All')],[max(lon(:,:,1),[],'All'),max(lon(:,:,1),[],'All')],'k--.')
%      hold on
%      geobasemap topographic %satellite %streets
%      hold off
%
%      if sav == 1
%           fig_nam = 'esp_fun_1';
%           print(fig_nam,'-depsc','-r750')
%           print(fig_nam,'-dpng','-r750')
%           savefig([fig_nam,'.fig'])
%           clf(1)
%      end
% end
%
% if plo == 1
%      figure(1000)
%      for i = 1:cou
%           pcolor(tra(:,:,i)')
%           xlabel('Longitude')
%           ylabel('Latitude')
%           axis tight
%           axis on
%           colormap('Jet')
%           colorbar
%           pause(1/100)
%      end
% end
%
% if sav == 1
%      fig_nam = 'esp_fun_2';
%      print(fig_nam,'-depsc','-r750')
%      print(fig_nam,'-dpng','-r750')
%      savefig([fig_nam,'.fig'])
%      clf(1)
% end
%
% if plo == 1
%      for i = 1:cou
%           figure(1000)
%           surfc(tra(:,:,i)')
%           view(45,45)
%           xlabel('Longitude')
%           ylabel('Latitude')
%           axis tight
%           axis on
%           colormap('Jet')
%           colorbar
%           pause(1/100)
%      end
% end
%
% if sav == 1
%      fig_nam = 'esp_fun_3';
%      print(fig_nam,'-depsc','-r750')
%      print(fig_nam,'-dpng','-r750')
%      savefig([fig_nam,'.fig'])
%      clf(1)
% end
%
% if plo == 1
%      for i = 1:cou
%           figure(1000)
%           contour(tra(:,:,i)','ShowText','On')
%           % view(45,45)
%           xlabel('Longitude')
%           ylabel('Latitude')
%           axis tight
%           axis on
%           colormap('Jet')
%           colorbar
%           pause(1/100)
%      end
% end
%
% if sav == 1
%      fig_nam = 'esp_fun_4';
%      print(fig_nam,'-depsc','-r750')
%      print(fig_nam,'-dpng','-r750')
%      savefig([fig_nam,'.fig'])
%      clf(1)
% end

%% Operating over tracers

%%
ind_ele = repmat(1:tra_num,tra_num*numel(tim));
ind_ele = ind_ele(:);
%      v = VideoWriter('data_mat2gray.avi')
%      open(v)
for i = 1:cou
    % Converting data-sets to gray-scale images
    ima_ref = mat2gray(tra(:,:,i)');
    [hei,wid] = size(ima_ref);
    if plo == 1
        figure(1000)
        imagesc(flipud(ima_ref))
        colormap('Gray')
        colorbar
        xlabel('Width')
        ylabel('Height')
        axis tight
        axis on
        xlim([1,wid])
        ylim([1,hei])
        % %                frame = getframe(gcf);
        % %                writeVideo(v,frame)
        if sav == 1
            fig_nam = 'esp_fun_5_opc';
            print(fig_nam,'-depsc','-r750')
            print(fig_nam,'-dpng','-r750')
            savefig([fig_nam,'.fig'])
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
    dat_ima = imageDatastore([mai_fol,'/Outputs/',res_fol,'/_png/*.png']);
    cd([mai_fol,'/Outputs/',res_fol,'/']);
elseif ispc
    cd([mai_fol,'\Outputs\']);
    % close(v)

    % Defining the datastore for images
    dat_ima = imageDatastore([mai_fol,'\Outputs\',res_fol,'\_png\*.png']);
    cd([mai_fol,'\Outputs\',res_fol,'\']);
elseif isunix
    cd([mai_fol,'/Outputs/']);
    % close(v)

    % Defining the datastore for images
    dat_ima = imageDatastore([mai_fol,'/Outputs/',res_fol,'/_png/*.png']);
    cd([mai_fol,'/Outputs/',res_fol,'/']);
end

if bac == 5
    % Transforming the datastore to adjust the contrast of the images
    his_ima = transform(dat_ima,@(x) histeq(x));
    if plo == 1
        %      v = VideoWriter('data_histeq.avi')
        %      open(v)
        for i = 1:cou
            figure(1000)
            tem_his_ima = read(his_ima);
            imagesc(flipud(tem_his_ima))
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
            fig_nam = 'esp_fun_6';
            print(fig_nam,'-depsc','-r750')
            print(fig_nam,'-dpng','-r750')
            savefig([fig_nam,'.fig'])
            clf(1)
        end
        %      close(v)
    end
end

% Transforming the datastore to adjust the contrast of the images
if bac == 5
    con_ima = transform(his_ima,@(x) imadjust(x,[],[],1.5)); %1.75
else
    con_ima = transform(dat_ima,@(x) imadjust(x,[],[],1.0)); %1.75
end

if plo == 1
    %      v = VideoWriter('data_imadjust.avi')
    %      open(v)
    for i = 1:cou
        figure(1000)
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
        fig_nam = 'esp_fun_7';
        print(fig_nam,'-depsc','-r750')
        print(fig_nam,'-dpng','-r750')
        savefig([fig_nam,'.fig'])
        clf(1)
    end
    %      close(v)
end

% Transforming the datastore to binarize the images
% bin_ima_mas = transform(his_ima,@imbinarize);
bin_ima_mas = transform(con_ima,@imbinarize);
if plo == 1
    %      v = VideoWriter('data_imbinarize.avi')
    %      open(v)
    for i = 1:cou
        figure(1000)
        tem_bin_ima_mas = read(bin_ima_mas);
        imagesc(flipud(tem_bin_ima_mas))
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
        fig_nam = 'esp_fun_8';
        print(fig_nam,'-depsc','-r750')
        print(fig_nam,'-dpng','-r750')
        savefig([fig_nam,'.fig'])
        clf(1)
    end
    %      close(v)
end

% Transforming the datastore to imcomplement the images
bin_ima_mas = transform(bin_ima_mas,@imcomplement);
if plo == 1
    %      v = VideoWriter('data_imcomplement.avi')
    %      open(v)
    for i = 1:cou
        figure(1000)
        tem_bin_ima_mas = read(bin_ima_mas);
        imagesc(flipud(tem_bin_ima_mas))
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
        fig_nam = 'esp_fun_9';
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
        figure(3000)
        imshow(mas)
    end

    mas = mat2gray(mas);
    if plo == 1
        figure(3000)
        imshow(mas)
    end

    mas = histeq(mas);
    if plo == 1
        figure(3000)
        imshow(mas)
    end

    % mas = imadjust(mas,[],[],1.5);
    mas = imbinarize(mas);
    if plo == 1
        figure(3000)
        imshow(mas)
    end

    mas = imresize(mas,[hei,wid]);
    if plo == 1
        figure(3000)
        imshow(mas)
    end

    imwrite(mas,'mas.png');

    mas = imread('mas.png');

    if sav == 1
        fig_nam = 'esp_fun_10';
        print(fig_nam,'-depsc','-r750')
        print(fig_nam,'-dpng','-r750')
        savefig([fig_nam,'.fig'])
        clf(3)
    end

    %%
    copy_of_bin_ima_mas = bin_ima_mas;
    reset(copy_of_bin_ima_mas)

    % Transforming the datastore to mask the images
    bin_ima_mas = transform(bin_ima_mas,@(x) immask_for_with_complete_map(x));

    if bac == 0

        esp_bin_ima_mas = bin_ima_mas;

        if ismac
            cd([mai_fol,'/Outputs/']);
            save('esp_bin_ima_mas.mat','esp_bin_ima_mas')
            cd([mai_fol,'/Outputs/',res_fol,'/']);
        elseif ispc
            cd([mai_fol,'\Outputs\']);
            save('esp_bin_ima_mas.mat','esp_bin_ima_mas')
            cd([mai_fol,'\Outputs\',res_fol,'\']);
        elseif isunix
            cd([mai_fol,'/Outputs/']);
            save('esp_bin_ima_mas.mat','esp_bin_ima_mas')
            cd([mai_fol,'/Outputs/',res_fol,'/']);
        else
            error('The code cannot be executed in this platform!');
        end

    end

    if plo == 1
        %      v = VideoWriter('data_immask.avi')
        %      open(v)
        for i = 1:cou
            figure(1000)
            tem_mas_ima = read(bin_ima_mas);
            tem_copy_of_bin_ima_mas = read(copy_of_bin_ima_mas);
            montage({mas,flipud(tem_copy_of_bin_ima_mas),flipud(tem_mas_ima)},'Size',[1,3])
            % %           frame = getframe(gcf);
            % %           writeVideo(v,frame)
        end
        if sav == 1
            fig_nam = 'esp_fun_11';
            print(fig_nam,'-depsc','-r750')
            print(fig_nam,'-dpng','-r750')
            savefig([fig_nam,'.fig'])
            clf(1)
        end
        %      close(v)
        clear('lat_raw','lon_raw');
    end
else
    esp_bin_ima_mas = [];
end

% Creating the background mask to avoid optimal locations or others (Background analysis)
% if bac == 1
%      % Transforming the datastore to mask the images
%      bac_mas = true(wid,hei);
%
%      if ismac
%           cd([mai_fol,'/Outputs/']);
%      elseif ispc
%           cd([mai_fol,'\Outputs\']);
%      elseif isunix
%           cd([mai_fol,'/Outputs/']);
%      else
%           error('The code cannot be executed in this platform!');
%      end
%
%      load('opt_loc_xy_0.mat');
%
%      if ismac
%           cd([mai_fol,'/Outputs/',res_fol,'/']);
%      elseif ispc
%           cd([mai_fol,'\Outputs\',res_fol,'\']);
%      elseif isunix
%           cd([mai_fol,'/Outputs/',res_fol,'/']);
%      else
%           error('The code cannot be executed in this platform!');
%      end
%      % opt_loc_xy = fliplr(opt_loc_xy);
%      for i = 1:size(opt_loc_xy,1)
%           bac_mas(opt_loc_xy(i,1)-1:opt_loc_xy(i,1)+1,opt_loc_xy(i,2)-1:opt_loc_xy(i,2)+1) = 0;
%      end
%
%      bac_mas = flipud(bac_mas');
%      imwrite(bac_mas,'bac_mas.png');
%
%      if plo == 1
%           figure(3000)
%           imshow(bac_mas)
%      end
%
%      bac_mas = imread('bac_mas.png');
%
%      if sav == 1
%           fig_nam = 'esp_fun_11';
%           print(fig_nam,'-depsc','-r750')
%           print(fig_nam,'-dpng','-r750')
%           savefig([fig_nam,'.fig'])
%           clf(3)
%      end
%
%      %%
%      reset(copy_of_bin_ima)
%
%      % inv_bin_ima = transform(bin_ima,@(x) imcomplement(x));
%
%      % Transforming the datastore to mask the images
%      bin_ima = transform(bin_ima,@(x) immask_bac_with_complete_map(x));
%      if plo == 1
%           %      v = VideoWriter('data_immask_bac.avi')
%           %      open(v)
%           for i = 1:cou
%                figure(1000)
%                tem_bac_mas_ima = read(bin_ima);
%                tem_copy_of_bin_ima = read(copy_of_bin_ima);
%                montage({bac_mas,imcomplement(flipud(tem_copy_of_bin_ima)),flipud(tem_bac_mas_ima)},'Size',[1,3])
%                % %           frame = getframe(gcf);
%                % %           writeVideo(v,frame)
%           end
%
%           if sav == 1
%                fig_nam = 'esp_fun_12';
%                print(fig_nam,'-depsc','-r750')
%                print(fig_nam,'-dpng','-r750')
%                savefig([fig_nam,'.fig'])
%                clf(3)
%           end
%           %      close(v)
%      end
% end

% Checking the appropriate image pre-processing
if plo == 1
    reset(bin_ima_mas);
    for i = 1:cou
        figure(100)
        imagesc(flipud(read(bin_ima_mas)))
        colormap('Gray')
    end
end

if plo == 1
    if sav == 1
        fig_nam = 'esp_fun_12';
        print(fig_nam,'-depsc','-r750')
        print(fig_nam,'-dpng','-r750')
        savefig([fig_nam,'.fig'])
        clf(1)
    end
end

% Defining the geographical region of interest

% fin_tim_pre = toc(ini_tim_pre);    % Ending time off

output = esp_bin_ima_mas;

% % % if bac == 0
% % %     output = struct('bin_ima_mas',bin_ima_mas,'res_fol',res_fol,'bac_bin_ima_mas',bac_bin_ima_mas);
% % % else
% % %     output = struct('bin_ima_mas',bin_ima_mas,'res_fol',res_fol);
% % % end

% if bac == 0
%      output = struct('plo',plo,'sav',sav,'bac',bac,'ras',ras,'tow',tow,'cou',cou,'hei',hei,'wid',wid,'lat',lat,'lon',lon,'sou',sou,'bin_ima',bin_ima,'ini_tim_pre',ini_tim_pre,'fin_tim_pre',fin_tim_pre,'sel_dis','sqeuclidean','dis','off','max_ite',25*numel(tim),'max_rep',1,'sco',sco,'res_fol',res_fol,'bac_bin_ima',bac_bin_ima);
% else
%      output = struct('plo',plo,'sav',sav,'bac',bac,'ras',ras,'tow',tow,'cou',cou,'hei',hei,'wid',wid,'lat',lat,'lon',lon,'sou',sou,'bin_ima',bin_ima,'ini_tim_pre',ini_tim_pre,'fin_tim_pre',fin_tim_pre,'sel_dis','sqeuclidean','dis','off','max_ite',25*numel(tim),'max_rep',1,'sco',sco,'res_fol',res_fol);
% end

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

function [out] = immask_for_with_complete_map(in)
mas = imread('mas.png');
in = flipud(in);
out = and(mas,in);
out = flipud(out);
end

% function [out] = immask_bac_with_complete_map(in)
% bac_mas = imread('bac_mas.png');
% in = flipud(in);
% in = imcomplement(in);
% out = and(bac_mas,in);
% out = flipud(out);
% end

%Any observations or/and suggestions for improvement of this code send to
%David Matajira at this email address: david.matajira@icloud.com

%Your contribution to improving this code will be acknowledged in
%revision section in this script and in the MatLab web page of the
%File Exchange - MATLAB Central - MathWorks
