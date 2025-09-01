%% Project #2 - Manager file
% David Matajira Rueda, B.Eng, M.Eng, D.Eng
% david.matajira-rueda@univ-reims.fr
% Reims - France
% Université de Reims Champagne-Ardenne - URCA
%
% January - 2025 - Last revision: January - 2025
% Functions: None
% Subfunctions: None
% Required *.m-files: None
% Required *.mat-files: Process
% Others: None

% Principal Investigator: Dr. Thomas Lauvaux

%% Global variables and others
global Back colors

%% LaTex enviroment
Back = 0;      % Back - Background color: White: 0 - Black: 1
LaTex_Script;

%% Warnings and errors
warning('off','all');

%% Engineering format
format short;

%% Complementary variables

%% Data loading
disp (' ');

tem_fol = pwd;
% load('fol.mat','fol');
% cd([fol,'\Files\_nc']);
cd('E:\wrfout_202309');
% cd('D:\To_Install\To_Run\CROOA\Files\_nc');
lis = dir;
ini = 5;
fin = size(lis,1);
fil = ncinfo(lis(ini).name);
[row_fil,col_fil] = size(fil.Variables);
ava_tra = {};
disp('Available data:')
for i=1:col_fil
    disp([num2str(i),' ',fil.Variables(i).Name]);
end

disp(' ');

%% Processing
% Selecting variables to be relocated
coo = input('Select the variable(s) related to the coordinates (latitude and longitude) and time to be relocated (no-tracers): (Use [1,2,3,...])');

disp(' ');

sel_fil = input('Select the remain variable(s) to be relocated (tracers): (Use [1,2,3,...])');
disp(' ');
for i = sel_fil
    disp(['The selected variable(s) is(are): ',fil.Variables(i).Name]);
end

sel_fil = [coo,sel_fil];

% Relocating selected variables
tem = [];
tra_1 = [];
tra_2 = [];
tra_4 = [];
dim = 0;

for j = ini:fin
    fil = ncinfo(lis(j).name);
    tra_1 = cat(4,tra_1,single(ncread(fil.Filename,'tracer_1',[1 1 2 1],[inf inf 1 inf],[1 1 1 1])));
    size(tra_1)
    tra_2 = cat(4,tra_2,single(ncread(fil.Filename,'tracer_2',[1 1 2 1],[inf inf 1 inf],[1 1 1 1])));
    size(tra_2)
    tra_4 = cat(4,tra_4,single(ncread(fil.Filename,'tracer_4',[1 1 2 1],[inf inf 1 inf],[1 1 1 1])));
    size(tra_4)
    XLAT = single(ncread(fil.Filename,'XLAT',[1 1 1],[inf inf 1],[1 1 1]));
    XLONG = single(ncread(fil.Filename,'XLONG',[1 1 1],[inf inf 1],[1 1 1]));
    XTIME = single(ncread(fil.Filename,'Times',[1 1],[1 inf],[1 1]));
    dim = dim + length(XTIME);
    for i = sel_fil
        if sum(i == coo)
            if sum(i == [2,3])
                tem = single(ncread(lis(j).name,fil.Variables(i).Name,[1 1 1],[inf inf 1],[1 1 1]));
            else
                tem = single(ncread(lis(j).name,fil.Variables(i).Name,[1 1],[1 inf],[1 1]));
            end
        else
            tem = single(ncread(lis(j).name,fil.Variables(i).Name,[1 1 2 1],[inf inf 1 inf],[1 1 1 1]));
        end

        siz_tem = size(tem);
        len_tem = length(siz_tem);
        dim_tem = {};

        for h = 1:len_tem
            dim_tem{1,2*h - 1} = [fil.Variables(i).Name,'_',num2str(h)];
            dim_tem{1,2*h} = siz_tem(h);
        end

        if i == coo
            fil_nam = [fil.Filename,'_mod.nc'];
            nccreate(fil_nam,fil.Variables(i).Name,'Dimensions',dim_tem,'FillValue','Disable');
            ncwrite(fil_nam,fil.Variables(i).Name,tem);
        else
            %     nccreate(fil_nam,fil.Variables(i).Name,'Dimensions',dim_tem,'FillValue','Disable');
            %     ncwrite(fil_nam,fil.Variables(i).Name,tem);
        end
    end
    tem = [];
end

%% Operating
tracer_x = tra_4 + (tra_1 - 300) + (tra_2 - 300);
tracer_y = tra_4;

emi_1 = ncread('wrfout_d04_2023-09-01_00_00_00','E_TRA1',[1 1 1 1],[inf inf 1 1],[1 1 1 1]);
emi_2 = ncread('wrfout_d04_2023-09-01_00_00_00','E_TRA2',[1 1 1 1],[inf inf 1 1],[1 1 1 1]);
E_TRA = emi_1 + emi_2;

size(tracer_x)

for h = 1:len_tem
    dim_tem_x{1,2*h - 1} = [fil.Variables(i).Name,'_x_',num2str(h)];
    dim_tem_x{1,2*h} = siz_tem(h);
end

fil_nam = 'Compilation.nc';

dim_tem_x{1,2*len_tem} = dim;%(fin - (ini - 1))*siz_tem(len_tem);

nccreate(fil_nam,'XTIME','Dimensions',{'XTIME_1',size(XTIME,1),'XTIME_2',size(XTIME,2)},'FillValue','Disable');
ncwrite(fil_nam,'XTIME',XTIME);

nccreate(fil_nam,'XLAT','Dimensions',{'XLAT_1',size(XLAT,1),'XLAT_2',size(XLAT,2)},'FillValue','Disable');
ncwrite(fil_nam,'XLAT',XLAT);

nccreate(fil_nam,'XLONG','Dimensions',{'XLONG_1',size(XLONG,1),'XLONG_2',size(XLONG,2)},'FillValue','Disable');
ncwrite(fil_nam,'XLONG',XLONG);

nccreate(fil_nam,'E_TRA','Dimensions',{'E_TRA_1',size(E_TRA,1),'E_TRA_2',size(E_TRA,2)},'FillValue','Disable');
ncwrite(fil_nam,'E_TRA',E_TRA);

nccreate(fil_nam,'tracer_x','Dimensions',dim_tem_x,'FillValue','Disable');
ncwrite(fil_nam,'tracer_x',tracer_x);

nccreate(fil_nam,'tracer_y','Dimensions',dim_tem_x,'FillValue','Disable');
ncwrite(fil_nam,'tracer_y',tracer_y);

cd(tem_fol);

%% Functions


%Any observations or/and suggestions for improvement of this code send to
%David Matajira at this email address: david.matajira@icloud.com

%Your contribution to improving this code will be acknowledged in
%revision section in this script and in the MatLab web page of the
%File Exchange - MATLAB Central - MathWorks


