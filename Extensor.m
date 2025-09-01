%% CROOA - Extensor file
% David Matajira Rueda, B.Eng, M.Eng, D.Eng
% david.matajira-rueda@univ-reims.fr
% Reims - France
% Université de Reims Champagne-Ardenne - URCA
%
% October - 2024 - Last revision: October - 2024
% Functions: None
% Subfunctions: None
% Required *.m-files: LaTex_Script
% Required *.mat-files: None
% Others: None

% Principal Investigator: Dr. Thomas Lauvaux

function Extensor

%% Global variables and others
global Back colors

%% LaTex enviroment
Back      = 0;      % Back - Background color: White: 0 - Black: 1
LaTex_Script;

%% Warnings and errors
warning('off','all');

%% Engineering format
format short;

%% Operating System selection
if ismac

     load('fol.mat','fol');

     fil_lis = dir([fol,'/Files','/*.',' ']);

     for i = 4:numel(fil_lis)
          fil = fullfile([fol,'/Files'],fil_lis(i).name);
          [fol,tem_fil] = fileparts(fil);

          copyfile(fil,fullfile([fol,'/_nc'], [tem_fil,'.','nc']));
          delete(fil)
          load('fol.mat','fol');
     end
elseif ispc

     load('fol.mat','fol')

     fil_lis = dir([fol,'\Files','\*.',' ']);

     for i = 4:numel(fil_lis)
          fil = fullfile([fol,'\Files'],fil_lis(i).name);
          [fol,tem_fil] = fileparts(fil);

          copyfile(fil,fullfile([fol,'\_nc'], [tem_fil,'.','nc']));
          delete(fil);
          load('fol.mat','fol')
     end
elseif isunix

     load('fol.mat','fol');

     fil_lis = dir([fol,'/Files','/*.',' ']);

     for i = 4:numel(fil_lis)
          fil = fullfile([fol,'/Files'],fil_lis(i).name);
          [fol,tem_fil] = fileparts(fil);

          copyfile(fil,fullfile([fol,'/_nc'], [tem_fil,'.','nc']));
          delete(fil)
          load('fol.mat','fol');
     end
else
     error('The code cannot be executed in this platform!');
end

end

%% Functions


%Any observations or/and suggestions for improvement of this code send to
%David Matajira at this email address: david.matajira@icloud.com

%Your contribution to improving this code will be acknowledged in
%revision section in this script and in the MatLab web page of the
%File Exchange - MATLAB Central - MathWorks
