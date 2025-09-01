%% CROOA - Creator file
% David Matajira Rueda, B.Eng, M.Eng, D.Eng
% david.matajira-rueda@univ-reims.fr
% Reims - France
% Université de Reims Champagne-Ardenne - URCA
%
% August - 2024 - Last revision: October - 2024
% Functions: None
% Subfunctions: None
% Required *.m-files: LaTex_Script
% Required *.mat-files: None
% Others: None

% Principal Investigator: Dr. Thomas Lauvaux

function Creator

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
tem = pwd;

%% Operating System selection
if ismac
     % Create tests folder
     mkdir('CROOA');
     fol = pwd;
     % Change current folder to tests folder in MAC OS
     cd([fol,'/CROOA/']);
     fol = pwd;
     mkdir('Files');
     mkdir('Inputs');
     mkdir('Outputs');
     % Adding the folder to the MatLab's path
     addpath(genpath([fol,'/Files/']));
     addpath(genpath([fol,'/Inputs/']));
     addpath(genpath([fol,'/Outputs/']));
     cd([fol,'/Files/']);
     mkdir('_nc');
     addpath(genpath([fol,'/Files/_nc/']));
     cd(fol);
     % Copy the inputs files (from To_Install/To_Inputs to CROOA/Inputs)
     fil_lis = dir([tem,'/To_Inputs']);

     for i = 3:numel(fil_lis)
          fil = fullfile([tem,'/To_Inputs'],fil_lis(i).name);
          copyfile(fil,fullfile([tem,'/CROOA/Inputs']));
     end
elseif ispc
     % Create tests folder
     mkdir('CROOA');
     fol = pwd;
     % Change current folder to tests folder in WINDOWS OS
     cd([fol,'\CROOA\']);
     fol = pwd;
     mkdir('Files');
     mkdir('Inputs');
     mkdir('Outputs');
     % Adding the folder to the MatLab's path
     addpath(genpath([fol,'\Files\']));
     addpath(genpath([fol,'\Inputs\']));
     addpath(genpath([fol,'\Outputs\']));
     cd([fol,'\Files\']);
     mkdir('_nc');
     addpath(genpath([fol,'\Files\_nc\']));
     cd(fol);
     % Copy the inputs files (from To_Install\To_Inputs to CROOA\Inputs)
     fil_lis = dir([tem,'\To_Inputs']);

     for i = 3:numel(fil_lis)
          fil = fullfile([tem,'\To_Inputs'],fil_lis(i).name);
          copyfile(fil,fullfile([tem,'\CROOA\Inputs']));
     end
elseif isunix
     % Create tests folder
     mkdir('CROOA');
     fol = pwd;
     % Change current folder to tests folder in LINUX OS
     cd([fol,'/CROOA/']);
     fol = pwd;
     mkdir('Files');
     mkdir('Inputs');
     mkdir('Outputs');
     % Adding the folder to the MatLab's path
     addpath(genpath([fol,'/Files/']));
     addpath(genpath([fol,'/Inputs/']));
     addpath(genpath([fol,'/Outputs/']));
     cd([fol,'/Files/']);
     mkdir('_nc');
     addpath(genpath([fol,'/Files/_nc/']));
     cd(fol);
     % Copy the inputs files (from To_Install/To_Inputs to CROOA/Inputs)
     fil_lis = dir([tem,'/To_Inputs']);

     for i = 3:numel(fil_lis)
          fil = fullfile([tem,'/To_Inputs'],fil_lis(i).name);
          copyfile(fil,fullfile([tem,'/CROOA/Inputs']));
     end
else
     error('The code cannot be executed in this platform!');
end

cd([fol,'/Inputs/']);
save('fol.mat','fol');
cd(tem);

end

%% Functions


%Any observations or/and suggestions for improvement of this code send to
%David Matajira at this email address: david.matajira@icloud.com

%Your contribution to improving this code will be acknowledged in
%revision section in this script and in the MatLab web page of the
%File Exchange - MATLAB Central - MathWorks
