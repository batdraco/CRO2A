%% Project #2 - Starter file
% David Matajira Rueda, B.Eng, M.Eng, D.Eng
% david.matajira-rueda@univ-reims.fr
% Reims - France
% Université de Reims Champagne-Ardenne - URCA
%
% November - 2023 - Last revision: November - 2024
% Functions: None
% Subfunctions: Project_Pre_Processing Project_Processing Project_Post_Processing
% Required *.m-files: None
% Required *.mat-files: Process
% Others: None

% Principal Investigator: Dr. Thomas Lauvaux

%% Global variables and others
global Back colors

%% Parallel Computing Enviroment
delete(gcp("nocreate"));
parpool('Processes');
% parpool('Threads');

%% LaTex enviroment
Back = 0;      % Back - Background color: White: 0 - Black: 1
LaTex_Script;

%% Warnings and errors
warning('off','all');

%% Engineering format 
format short;

%% Complementary variables
disp (' ')
disp('Available analisys:')
disp('                   0 Complete (foreground and background)')
disp('                   1 Foreground')
disp('                   2 Background')
disp (' ')

com = input('Select the analisys tracer to be analyzed: ');

vec_tes = input('Enter the number of stations you want to process: ');

esp_mas = input('Do you want to process an especial mask? (Y/N) ','s');

t_i = tic;

tem = pwd;
load('fol.mat','fol');
cd([fol,'\Files\_nc']);
% cd('E:\wrfout_202309_v2025');
lis = dir;
fil = ncinfo(lis(3).name);
[row_fil,col_fil] = size(fil.Variables);
ava_tra = {};
disp('Available data:')
for i=1:col_fil
    disp([num2str(i),' ',fil.Variables(i).Name]);
end

%% Selecting tracer for foreground and background analysis
if com == 0
    sel_fil_for = input('Select the tracer to be analyzed (foreground): (Use [1,2,3,...])');
    sel_fil_bac = input('Select the tracer to be analyzed (background): (Use [1,2,3,...])');
    if esp_mas == 'Y'
        sel_fil_esp = input('Select the tracer to be used as especial mask: (Use [1,2,3,...])');
    else
        sel_fil_esp = 0;
    end

    con = 1;
    if size(sel_fil_for,2) ~= 1
        for i = sel_fil_for
            if con == 1
                disp(['The selected tracer(s) is(are) (foreground): ',fil.Variables(i).Name])
            else
                disp(['                                ',fil.Variables(i).Name])
            end
            con = con + 1;
        end
    else
        disp(['The selected tracer(s) is (foreground): ',fil.Variables(sel_fil_for).Name])
    end

    con = 1;
    if size(sel_fil_bac,2) ~= 1
        for i = sel_fil_bac
            if con == 1
                disp(['The selected tracer(s) is(are) (background): ',fil.Variables(i).Name])
            else
                disp(['                                ',fil.Variables(i).Name])
            end
            con = con + 1;
        end
    else
        disp(['The selected tracer(s) is (background): ',fil.Variables(sel_fil_bac).Name])
    end

    if esp_mas == 'Y'
        con = 1;
        if size(sel_fil_esp,2) ~= 1
            for i = sel_fil_esp
                if con == 1
                    disp(['The selected tracer(s) is(are) (especial mask): ',fil.Variables(i).Name])
                else
                    disp(['                                ',fil.Variables(i).Name])
                end
                con = con + 1;
            end
        else
            disp(['The selected tracer(s) is (especial mask): ',fil.Variables(sel_fil_esp).Name])
        end
    else
        sel_fil_esp = 0;
    end

    %% Selecting tracer for foreground analysis
elseif com == 1
    sel_fil_for = input('Select the tracer to be analyzed (foreground): (Use [1,2,3,...])');
    if esp_mas == 'Y'
        sel_fil_esp = input('Select the tracer to be used as especial mask: (Use [1,2,3,...])');
    else
        sel_fil_esp = 0;
    end

    con = 1;
    if size(sel_fil_for,2) ~= 1
        for i = sel_fil_for
            if con == 1
                disp(['The selected tracer(s) is(are) (foreground): ',fil.Variables(i).Name])
            else
                disp(['                                ',fil.Variables(i).Name])
            end
            con = con + 1;
        end
    else
        disp(['The selected tracer(s) is (foreground): ',fil.Variables(sel_fil_for).Name])
    end

    if esp_mas == 'Y'
        con = 1;
        if size(sel_fil_esp,2) ~= 1
            for i = sel_fil_esp
                if con == 1
                    disp(['The selected tracer(s) is(are) (especial mask): ',fil.Variables(i).Name])
                else
                    disp(['                                ',fil.Variables(i).Name])
                end
                con = con + 1;
            end
        else
            disp(['The selected tracer(s) is (especial mask): ',fil.Variables(sel_fil_esp).Name])
        end
    else
        sel_fil_esp = 0;
    end
    %% Selecting tracer for background analysis
elseif com == 2
    sel_fil_bac = input('Select the tracer to be analyzed (background): (Use [1,2,3,...])');
    if esp_mas == 'Y'
        sel_fil_esp = input('Select the tracer to be used as especial mask: (Use [1,2,3,...])');
    else
        sel_fil_esp = 0;
    end

    con = 1;
    if size(sel_fil_bac,2) ~= 1
        for i = sel_fil_bac
       
            if con == 1
                disp(['The selected tracer(s) is(are) (background): ',fil.Variables(i).Name])
            else
                disp(['                                ',fil.Variables(i).Name])
            end
            con = con + 1;
        end
    else
        disp(['The selected tracer(s) is (background): ',fil.Variables(sel_fil_bac).Name])
    end

    if esp_mas == 'Y'
        con = 1; 
        if size(sel_fil_esp,2) ~= 1
            for i = sel_fil_esp
                if con == 1
                    disp(['The selected tracer(s) is(are) (especial mask): ',fil.Variables(i).Name])
                else
                    disp(['                                ',fil.Variables(i).Name])
                end
                con = con + 1;
            end
        else
            disp(['The selected tracer(s) is (especial mask): ',fil.Variables(sel_fil_esp).Name])
        end
    else
        sel_fil_esp = 0;
    end
else
    disp('There is nothing to do!')
end

cd(tem);

cur = input('Do you want to include the current network? (Y/N) ','s');
if cur == 'Y'
    cur_num = 1;
else 
    cur_num = 0;
end

plo = input('Do you want to plot the figures? (Y/N) ','s');
if plo == 'Y'
    plo = 1;
    sav = input('Do you want to save the figures? (Y/N) ','s');
    if sav == 'Y'
        sav = 1;
    else
        sav = 0;
    end
else 
    plo = 0;
    sav = 0;
end

% Batch processing setting points
for ini_tes = vec_tes % Initial point of the test (lower number of towers)
    ste_tes = ini_tes; % Step size of points to test
    fin_tes = ini_tes; % Final point of the test (upper number of towers)

    reset(gpuDevice)

    %% Operating System selection
    % Load the tests folder
    load('fol.mat','fol');

    if ismac
        % Change current folder to tests folder in MAC OS
        cd(fol);
        % Adding the folder to the MatLab's path
        % addpath(['/home/',user,'/']);
        addpath(genpath([fol,'/Files/']));
        addpath(genpath([fol,'/Inputs/']));
        addpath(genpath([fol,'/Outputs/']));
    elseif ispc
        % Change current folder to tests folder in WINDOWS OS
        cd(fol);
        % Adding the folder to the MatLab's path
        addpath(genpath([fol,'\Files\']))
        addpath(genpath([fol,'\Inputs\']))
        addpath(genpath([fol,'\Outputs\']))
    elseif isunix
        % Change current folder to tests folder in LINUX OS
        cd(fol);
        % Adding the folder to the MatLab's path
        % addpath(['/home/',user,'/']);
        addpath(genpath([fol,'/Files/']));
        addpath(genpath([fol,'/Inputs/']));
        addpath(genpath([fol,'/Outputs/']));
    else
        error('The code cannot be executed in this platform!');
    end

    %% Data loading


    %% Complementary variables


    %% To normalize


    %% Function conversion

    
    %% Processing
    if com == 0 || com == 1
        disp('Please wait, the  foreground is starting...!')

        %% ( foreground)
        % [output_pre_for] = Project_Pre_Processing(sel_fil_for,cur_num,plo,0  ,0  ,0  ,sav,sel_fil_esp,0); %Global
        [output_pre_for] = Project_Pre_Processing(sel_fil_for,cur_num,plo,0  ,1  ,0  ,sav,sel_fil_esp,0); %GrandEst
        %                                        (tra_sel    ,cur_num,plo,sou,raw,bac,sav,mas_tra_sel,mai_tra_mas)
        waitfor(output_pre_for);
        save('output_pre_for.mat','output_pre_for');
        close all
        clearvars -except ini_tes ste_tes fin_tes bac_bin_ima sin_mul_tes fol cla_tes com sel_fil_for sel_fil_bac sel_fil_esp cur_num plo sav
        load('output_pre_for')
        input = output_pre_for;

        disp('Finishing Pre-Processing! (foreground)')

        for cla_tes = ini_tes:ste_tes:fin_tes
            [output_for] = Project_Processing(cla_tes,10,input);
            waitfor(output_for);
            save('output_for.mat','output_for');
            close all
            clearvars -except ini_tes ste_tes fin_tes cla_tes input sin_mul_tes fol cla_tes com  sel_fil_for sel_fil_bac sel_fil_esp cur_num plo sav
            load('output_for')
            input_pos = output_for;

            disp('Finishing Processing! (foreground)')

            [output_pos_for] = Project_Post_Processing(input_pos);
            waitfor(output_pos_for);
            save('output_pos_for.mat','output_pos_for');
            save(['results_for_',num2str(cla_tes),'.mat'],'output_pos_for');
        end

        disp('Finishing Post-Processing! (foreground)')

    end


        %% Pause
        pause(5)
    if com == 0 || com == 2

        disp('Please wait, the background is starting...!')

        % if sou == 1
        %      load('Process.mat');
        %      sound(y3,fs)
        % end

        %% Operating System selection
        % Load the tests folder
        load('fol.mat','fol');

        if ismac
            % Change current folder to tests folder in MAC OS
            cd(fol);
            % Adding the folder to the MatLab's path
            % addpath(['/home/',user,'/']);
            addpath(genpath([fol,'/Files/']));
            addpath(genpath([fol,'/Inputs/']));
            addpath(genpath([fol,'/Outputs/']));
        elseif ispc
            % Change current folder to tests folder in WINDOWS OS
            cd(fol);
            % Adding the folder to the MatLab's path
            addpath(genpath([fol,'\Files\']))
            addpath(genpath([fol,'\Inputs\']))
            addpath(genpath([fol,'\Outputs\']))
        elseif isunix
            % Change current folder to tests folder in LINUX OS
            cd(fol);
            % Adding the folder to the MatLab's path
            % addpath(['/home/',user,'/']);
            addpath(genpath([fol,'/Files/']));
            addpath(genpath([fol,'/Inputs/']));
            addpath(genpath([fol,'/Outputs/']));
        else
            error('The code cannot be executed in this platform!');
        end

        %% (background)

        % [output_pre_bac] = Project_Pre_Processing(sel_fil_bac,cla_tes,plo,0  ,0  ,1  ,sav,0          ,0); %Global
        [output_pre_bac] = Project_Pre_Processing(sel_fil_bac,cla_tes,plo,0  ,0  ,1  ,sav,0          ,1); %GrandEst
        %                                        (tra_sel    ,cur_num,plo,sou,raw,bac,sav,mas_tra_sel,mai_tra_mas)
        waitfor(output_pre_bac);
        save('output_pre_bac.mat','output_pre_bac');
        close all
        clearvars -except ini_tes ste_tes fin_tes bac_bin_ima sin_mul_tes fol cla_tes com sel_fil_for sel_fil_bac sel_fil_esp cur_num plo sav
        load('output_pre_bac')
        input = output_pre_bac;

        disp('Finishing Pre-Processing! (background)')

        for cla_tes = ini_tes:ste_tes:fin_tes
            [output_bac] = Project_Processing(cla_tes,10,input);
            waitfor(output_bac);
            save('output_bac.mat','output_bac');
            close all
            clearvars -except ini_tes ste_tes fin_tes cla_tes input sin_mul_tes fol cla_tes com  sel_fil_for sel_fil_bac sel_fil_esp cur_num plo sav
            load('output_bac')
            input_pos = output_bac;

            disp('Finishing Processing! (background)')

            [output_pos_bac] = Project_Post_Processing(input_pos);
            waitfor(output_pos_bac);
            save('output_pos_bac.mat','output_pos_bac');
            save(['results_bac_',num2str(cla_tes),'.mat'],'output_pos_bac');
        end

        disp('Finishing Post-Processing! (background)')

    end
end

t_f = toc

%% Functions


%Any observations or/and suggestions for improvement of this code send to
%David Matajira at this email address: david.matajira@icloud.com

%Your contribution to improving this code will be acknowledged in
%revision section in this script and in the MatLab web page of the
%File Exchange - MATLAB Central - MathWorks

