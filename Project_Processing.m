%% Project #2 - Processing
% David Matajira Rueda, B.Eng, M.Eng, D.Eng
% david.matajira-rueda@univ-reims.fr
% Reims - France
% Université de Reims Champagne-Ardenne - URCA
%
% June - 2023 - Last revision: April - 2024
% Functions: None
% Subfunctions: None
% Required *.m-files: None
% Required *.mat-files: None
% Others: None

% Principal Investigator: Dr. Thomas Lauvaux

function [output] = Project_Processing(num_cla,per_res,input)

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

%% Complementary variables
ini_tim_pro = tic;  % Starting time on

plo = input.plo;
sav = input.sav;
ras = input.ras;
RAS = input.RAS;
tow = input.tow;
bac = input.bac;
cou = input.cou;
wid = input.wid;
hei = input.hei;
lat = input.lat;
lon = input.lon;
sou = input.sou;
sco = input.sco;
dis = input.dis;
% dat_ima = input.dat_ima;
bin_ima = input.bin_ima;

sel_dis = input.sel_dis;
max_ite = input.max_ite;
max_rep = input.max_rep;

sol_cen = [];

res_fol = input.res_fol;

if bac == 1
     load('fol.mat','fol');
     if ismac

     elseif ispc
          cd([fol,'\Outputs\']);
     elseif isunix
          cd([fol,'/Outputs/']);
     else
          error('The code cannot be executed in this platform!');
     end

     load('bac_bin_ima.mat')
     reset(bac_bin_ima)
     load('fol.mat','fol');

     if ismac
          cd([fol,'/Outputs/',res_fol,'/']);
     elseif ispc
          cd([fol,'\Outputs\',res_fol,'\']);
     elseif isunix
          cd([fol,'/Outputs/',res_fol,'/']);
     else
          error('The code cannot be executed in this platform!');
     end
end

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

%% Processing
if sou == 1
     sound(y1,fs);
     pause(1);
     sound(y7,fs);
end

% Initializing the number of images to be processed
ima = 1;
emp_ima = []; % Empty image control
reset(bin_ima)
% w = waitbar(0,'Starting...');

% v1 = VideoWriter('data_ini.avi');
% open(v1);
%
% v2 = VideoWriter('data_clu.avi');
% open(v2);
%
% v3 = VideoWriter('data_clu_alt.avi');
% open(v3);
%
% v4 = VideoWriter('data_dis.avi');
% open(v4);
%
% v5 = VideoWriter('data_pos.avi');
% open(v5);

% while ima <= cou
for ima = 1:cou

     % waitbar(ima/cou,w,['Processing image ',num2str(ima),'...']);
     disp(['Processing the image #',num2str(ima),'...'])

     if plo == 1
          figure(9)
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
          % frame2 = getframe(gcf);
          % writeVideo(v2,frame2);
     end

     if bac == 1
          reset(bac_bin_ima)
          bac_bin_ima_tem = read(bac_bin_ima);
          bin_ima_tem = read(bin_ima);
          % bin_ima_tem = and(imcomplement(flipud(bac_bin_ima_tem)),bin_ima_tem);
          bin_ima_tem = and(imcomplement((bac_bin_ima_tem)),bin_ima_tem);
          mas = imread('mas.png');
          bin_ima_tem = and(flipud(mas),bin_ima_tem);
     else
          bin_ima_tem = read(bin_ima);
     end

     [hei,wid] = size(bin_ima_tem);

     if plo == 1
          figure(1)
          % imagesc(flipud(bin_ima_tem))
          imagesc(bin_ima_tem)
          xlabel('Width')
          ylabel('Height')
          alt_col = [0 0 0; 1 1 1];
          colormap(alt_col)
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          hold on
          % frame1 = getframe(gcf);
          % writeVideo(v1,frame1);
          if sav == 1
               fig_nam = 'pro_1';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
               clf(1)
          end
     end

     poi = [];

     % Selecting points to be processed
     [poi(:,1),poi(:,2)] = find(bin_ima_tem' == 1);

     if isempty(poi) || size(poi,1) < num_cla
          emp_ima = [emp_ima;ima];
          continue
     end

     % if size(poi,1) < num_cla
     %     emp_ima = [emp_ima;ima];
     %     continue
     % end

     % Determining the initial particular cluster size
     [tem_clu_row,tem_clu_col] = size(poi);
     % tem_sco = flipud(sco);
     tem_sco = sco;
     % poi(:,3) = tem_sco(bin_ima_tem' == 1);
     for i = 1:tem_clu_row
          poi = [poi;repmat([poi(i,1),poi(i,2)],[round(tem_sco(poi(i,2),poi(i,1))./100,0),1])];
     end

     % Including the current towers information
     % if ~isnan(tow)
     %      poi = [poi;[tow,round(0.025*cou,0)*tem_clu_row*ones(size(tow,1),1)]];
     % end
     if ~isnan(tow)
          poi = [poi;repmat(tow,[round(0.025*cou,0)*tem_clu_row,1])];
     end

     % Determining the final particular cluster size
     [clu_row,clu_col] = size(poi);

     % Saving the number of data-points
     num_poi(ima,1) = clu_row;

     if plo == 1
          figure(4)
          scatterhist(poi(:,1),poi(:,2),'Location','SouthWest','Kernel','Overlay','Marker','.','MarkerSize',2.5,'Color',colors(10,:),'Direction','Out','LineWidth',1.0,'Style','Bar');
          xlim([1,wid])
          ylim([1,hei])
          xlabel('Width')
          ylabel('Height')
          % title(['Processing image #',num2str(ima),'...'])
          % frame4 = getframe(gcf);
          % writeVideo(v4,frame4);
          if sav == 1
               fig_nam = 'pro_2';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
          end
     end

     if plo == 1
          figure(1)
          plot(poi(:,1),poi(:,2),'LineStyle','None','Marker','.','MarkerSize',3.75,'Color',colors(10,:))
          xlabel('Width')
          ylabel('Height')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          hold on
          % frame1 = getframe(gcf);
          % writeVideo(v1,frame1);
          if sav == 1
               fig_nam = 'pro_3';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
          end
     end

     hei_gri = floor(linspace(1,hei,num_cla + 1));    % Latitude points for griding
     wid_gri = floor(linspace(1,wid,num_cla + 1));    % Longitude points for griding

     for i = 2:num_cla
          if plo == 1
               figure(1)
               xline(wid_gri(i),'LineStyle','-','LineWidth',0.75,'Color','k')
               yline(hei_gri(i),'LineStyle','-','LineWidth',0.75,'Color','k')
               legend('Off')
               % frame1 = getframe(gcf);
               % writeVideo(v1,frame1);
          end
     end

     if sav == 1
          fig_nam = 'pro_13';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
     end

     s_r = sum(bin_ima_tem,2);    % Latitude elements sum
     s_c = sum(bin_ima_tem,1);    % Longitude elements sum

     if plo == 1
          figure(1)
          plot((1:length(s_c)),s_c,'Color',colors(1,:),'LineStyle',':','LineWidth',1.75)
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          hold on
          plot(s_r,(1:length(s_r)),'Color',colors(2,:),'LineStyle',':','LineWidth',1.75)
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          hold on
          % frame1 = getframe(gcf);
          % writeVideo(v1,frame1);
          if sav == 1
               fig_nam = 'pro_4';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
          end
     end

     % Defining horizontal lines
     for i = 1:num_cla
          if i == num_cla
               [~,loc_hei_tem(i)] = max(s_r(hei_gri(i):hei_gri(end)));
          else
               [~,loc_hei_tem(i)] = max(s_r(hei_gri(i):hei_gri(i+1) - 1));
          end
          % loc_hei(i) = loc_hei_tem(i) + (i - 1)*floor((hei - 1)/num_cla);
          loc_hei(i) = loc_hei_tem(i) + hei_gri(i) - 1;
          if plo == 1
               figure(1)
               legend('Off')
               yline(loc_hei(i),'LineStyle','--','Color','g') %colors(4,:)
               % frame1 = getframe(gcf);
               % writeVideo(v1,frame1);
          end
     end

     % Defining vertical lines
     for i = 1:num_cla
          if i == num_cla
               [~,loc_wid_tem(i)] = max(s_c(wid_gri(i):wid_gri(end)));
          else
               [~,loc_wid_tem(i)] = max(s_c(wid_gri(i):wid_gri(i+1) - 1));
          end
          % loc_wid(i) = loc_wid_tem(i) + (i - 1)*floor((wid - 1)/num_cla);
          loc_wid(i) = loc_wid_tem(i) + wid_gri(i) - 1;
          if plo == 1
               figure(1)
               legend('Off')
               xline(loc_wid(i),'LineStyle','--','Color','g') %colors(4,:)
               hold on
               % frame1 = getframe(gcf);
               % writeVideo(v1,frame1);
          end
     end

     loc_cen = [];

     for i = 1:num_cla
          [val_ind,loc_ind] = find(bin_ima_tem(loc_hei(i),loc_wid(:)) == 1);
          loc_cen = [loc_cen;[repmat(loc_hei(i),length(loc_ind),1),loc_wid(loc_ind)']];      % Grid points for maximals
     end

     if plo == 1
          figure(1)
          plot(loc_cen(:,2),loc_cen(:,1),'LineStyle','None','Marker','x','MarkerSize',5,'MarkerEdgeColor','g','MarkerFaceColor','g') %colors(5,:)
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          hold on
          % frame1 = getframe(gcf);
          % writeVideo(v1,frame1);
          if sav == 1
               fig_nam = 'pro_5';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
          end
     end

     %% Centroids selection
     % % % if size(loc_cen,1) >= num_cla
     % % %     sta_poi = [];
     % % %     sta_poi(:,:) = loc_cen(randperm(size(loc_cen,1),num_cla),1:2); % Centroids for testing
     % % % else
     % % %     sta_poi = [];
     % % %     % sta_poi = 'Uniform'; % k-means
     % % %     sta_poi = 'Sample'; % k-medooids
     % % % end

     if size(loc_cen,1) >= num_cla
          sta_poi = [];
          for i = 1:num_cla
               sta_poi(:,:,i) = loc_cen(randperm(size(loc_cen,1),num_cla),1:2);
          end
          if plo == 1
               figure(1)
               plot(sta_poi(:,2),sta_poi(:,1),'LineStyle','None','Marker','o','MarkerSize',7.5,'MarkerEdgeColor','k','MarkerFaceColor','None') %colors(5,:)
               axis tight
               axis on
               xlim([1,wid])
               ylim([1,hei])
               hold on
               % frame1 = getframe(gcf);
               % writeVideo(v1,frame1);

               title(num2str(ima))
               pause(1.5)
               disp(num2str(ima))

               if sav == 1
                    fig_nam = 'pro_14';
                    print(fig_nam,'-depsc','-r750')
                    print(fig_nam,'-dpng','-r750')
                    savefig([fig_nam,'.fig'])
               end
          end
          sta_poi(:,:,2:num_cla) = [];
          sta_poi = fliplr(sta_poi);
     else
          sta_poi = [];
          % sta_poi = 'Uniform'; % k-means
          sta_poi = 'Sample'; % k-medooids
     end

     % % % if ~ischar(sta_poi)
     % % %      sta_poi(:,1) = hei + 1 - sta_poi(:,1);
     % % % end
     % % % sta_poi
     % sta_poi = 'Sample';

     % sta_poi = 'Sample';

     gpu_dat_pro = gpuArray(poi);

     %% Clustering
     % k-means clustering
     % [loc_cla,tes_cen,sumd_pro,D_pro] = kmeans(poi,num_cla,'Distance',sel_dis,'EmptyAction','Singleton','OnlinePhase','On','MaxIter',max_ite,'Replicates',(1/num_cla)*num_cla*max_rep,'Start',sta_poi,'Options',statset('Display',dis,'UseParallel',1));
     % k-medoids clustering
     [loc_cla_gpu,tes_cen_gpu,sumd_pro_gpu,D_pro_gpu] = kmedoids(gpu_dat_pro,num_cla,'OnlinePhase','On','Distance',sel_dis,'Options',statset('Display',dis,'MaxIter',max_ite,'UseParallel',1),'Replicates',(1/num_cla)*num_cla*max_rep,'PercentNeighbors',48/size(poi,1),'Start',sta_poi);
     % [loc_cla,tes_cen,sumd_pro,D_pro] = kmedoids(poi,num_cla,'OnlinePhase','On','Distance',sel_dis,'Options',statset('Display',dis,'MaxIter',max_ite,'UseParallel',1),'Replicates',(2/num_cla)*num_cla*max_rep,'PercentNeighbors',48/size(poi,1),'Start',sta_poi);

     loc_cla = gather(loc_cla_gpu);
     tes_cen = gather(tes_cen_gpu);
     sumd_pro = gather(sumd_pro_gpu);
     D_pro = gather(D_pro_gpu);

     [tes_cen(:,2),tes_cen(:,1)] = worldToSubscript(RAS,tes_cen(:,1),tes_cen(:,2));

     if sou == 1 && ima == 1
          sound(y16,fs);
     end

     if plo == 1
          for i=1:num_cla
               figure(1)
               plot(poi(loc_cla==i,1),poi(loc_cla==i,2),'LineStyle','None','Marker','x','MarkerSize',1.5,'MarkerEdgeColor',colors(i,:),'MarkerFaceColor',colors(i,:))
               axis tight
               axis on
               xlim([1,wid])
               ylim([1,hei])
               hold on
               % frame1 = getframe(gcf);
               % writeVideo(v1,frame1);

               figure(2)
               plot(poi(loc_cla==i,1),poi(loc_cla==i,2),'LineStyle','None','Marker','x','MarkerSize',1.5,'MarkerEdgeColor',colors(i,:),'MarkerFaceColor',colors(i,:))
               axis tight
               axis on
               xlim([1,wid])
               ylim([1,hei])
               hold on
               % frame3 = getframe(gcf);
               % writeVideo(v3,frame3);
          end

          figure(1)
          plot(tes_cen(:,1)',tes_cen(:,2)','LineStyle','None','Marker','^','MarkerSize',1.5,'MarkerEdgeColor','r','MarkerFaceColor','r')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          % hold on
          % frame1 = getframe(gcf);
          % writeVideo(v1,frame1);
          if sav == 1
               fig_nam = 'pro_6';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
          end

          figure(2)
          plot(tes_cen(:,1)',tes_cen(:,2)','LineStyle','None','Marker','^','MarkerSize',2.5,'MarkerEdgeColor','r','MarkerFaceColor','r')
          xlabel('Width')
          ylabel('Height')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          % hold on
          % frame3 = getframe(gcf);
          % writeVideo(v3,frame3);
          if sav == 1
               fig_nam = 'pro_7';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
          end

          % if ~sum(isnan(tes_cen(:,1))) && ~sum(isnan(tes_cen(:,2)))
          for i = 1:num_cla
               figure(9)
               %  x-y to From geographical
               [lat_eva,lon_eva] = intrinsicToGeographic(ras,tes_cen(i,1),tes_cen(i,2));

               geoscatter(lat_eva,lon_eva,[],colors(i,:),'Filled','^')
               geobasemap topographic %satellite %streets
               geolimits([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')])
               hold on
               % frame2 = getframe(gcf);
               % writeVideo(v2,frame2);
          end
          % end
          if sav == 1
               fig_nam = 'pro_8';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
          end
     end

     if plo == 1
          figure(1)
          plot(tes_cen(:,1)',tes_cen(:,2)','LineStyle','None','Marker','+','MarkerSize',1.5,'MarkerEdgeColor','r')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          hold on
          figure(1)
          plot(tes_cen(:,1)',tes_cen(:,2)','LineStyle','None','Marker','^','MarkerSize',5,'MarkerEdgeColor','k')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          hold off
          % frame1 = getframe(gcf);
          % writeVideo(v1,frame1);
          if sav == 1
               fig_nam = 'pro_9';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
          end

          figure(2)
          plot(tes_cen(:,1)',tes_cen(:,2)','LineStyle','None','Marker','+','MarkerSize',5,'MarkerEdgeColor','r')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          hold on
          figure(2)
          plot(tes_cen(:,1)',tes_cen(:,2)','LineStyle','None','Marker','^','MarkerSize',5,'MarkerEdgeColor','k')
          xlabel('Width')
          ylabel('Height')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          hold off
          % frame3 = getframe(gcf);
          % writeVideo(v3,frame3);
          if sav == 1
               fig_nam = 'pro_10';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
          end

          figure(9)
          for i=1:num_cla
               % x-y to From geographical
               [lat_eva,lon_eva] = intrinsicToGeographic(ras,tes_cen(i,1),tes_cen(i,2));

               geoscatter(lat_eva,lon_eva,[],colors(i,:),'Filled','^')
               geobasemap topographic %satellite %streets
               geolimits([min(lat,[],'All') max(lat,[],'All')],[min(lon,[],'All') max(lon,[],'All')])
               hold on
               % frame2 = getframe(gcf);
               % writeVideo(v2,frame2);
          end
          hold off
     end
     if sav == 1
          fig_nam = 'pro_11';
          print(fig_nam,'-depsc','-r750')
          print(fig_nam,'-dpng','-r750')
          savefig([fig_nam,'.fig'])
     end

     if plo == 1
          figure(5)
          gscatter(tes_cen(:,1),tes_cen(:,2),[1:num_cla]') %,[],colors(i,:),'Filled','o')
          xlabel('Width')
          ylabel('Height')
          legend('Off')
          axis tight
          axis on
          xlim([1,wid])
          ylim([1,hei])
          hold on
          % frame5 = getframe(gcf);
          % writeVideo(v5,frame5);
          if sav == 1
               fig_nam = 'pro_12';
               print(fig_nam,'-depsc','-r750')
               print(fig_nam,'-dpng','-r750')
               savefig([fig_nam,'.fig'])
          end
     end

     sol_cen = [sol_cen;tes_cen];
     sol_cen_cla(:,:,ima) = tes_cen;

     if plo == 1
          clf(1)
          clf(2)
          clf(9)
          clf(4)
          clf(5)
     end

     % ima = ima + 1;

     if sou == 1
          sound(y6,fs);
     end
end

% close(v1);
% close(v2);
% close(v3);
% close(v4);
% close(v5);

% close(w)

fin_tim_pro = toc(ini_tim_pro);    % Ending time off

% Updating the variables of the process
input.ini_tim_pro = ini_tim_pro;
input.fin_tim_pro = fin_tim_pro;
input.sol_cen = sol_cen;
% input.sol_cen_cla = sol_cen_cla;
input.num_cla = num_cla;
input.per_res = per_res;
input.emp_ima = emp_ima;

output = input;

% save('output.mat','output');

if sou == 1
     sound(y10,fs);
     pause(1);
     sound(y5,fs);
end
end

%% Functions

function [out] = immask_bac_with_complete_map_(in)
bac_mas = imread('bac_mas.png');
in = flipud(in);
in = imcomplement(in);
out = and(imcomplement(bac_mas),in);
out = flipud(out);
end

% function [out] = immask_bac_com(in)
% bac_mas = imread('bac_mas.png');
% in = flipud(in);
% in = imcomplement(in);
% out = and(imcomplement(bac_mas),in);
% out = flipud(out);
% end


%Any observations or/and suggestions for improvement of this code send to
%David Matajira at this email address: david.matajira@icloud.com

%Your contribution to improving this code will be acknowledged in
%revision section in this script and in the MatLab web page of the
%File Exchange - MATLAB Central - MathWorks
