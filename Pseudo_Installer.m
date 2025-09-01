%% CROOA - Pseudo-Installer file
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

function Pseudo_Installer

%% Global variables and others
global Back colors

%% LaTex enviroment
Back      = 0;      % Back - Background color: White: 0 - Black: 1
LaTex_Script;

%% Warnings and errors
warning('off','all');

%% Engineering format
format short;

%% Installing
disp('CROOA is creating the required folders fot its processing!')
Creator

ext = input('Do have your files to be analyzed the *.nc extension? (Y/N)','s');
if ext == 'Y'
    disp('Move your files to \To_Install\To_Run\CROOA\Files\_nc')
elseif ext == 'N'
    disp('If your files to be analyzed have the *.nc extension, move them to \To_Install\To_Run\CROOA\Files')

    mov = input('Have you already move your file to be analyzed to the folder? (Y)','s');
    waitfor(mov)
    disp('CROOA is adding the *.nc extension to the files to be analyzed!')
    Extensor
else
    disp('What are you doing? It is ''Y'' or ''N''!')
end

end

%% Functions


%Any observations or/and suggestions for improvement of this code send to
%David Matajira at this email address: david.matajira@icloud.com

%Your contribution to improving this code will be acknowledged in
%revision section in this script and in the MatLab web page of the
%File Exchange - MATLAB Central - MathWorks
