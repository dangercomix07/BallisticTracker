function repo = setup_path()
% SETUP_PATH Add folders to MATLAB path in a repeatable way.
%
% Usage:
%   repo = setup_path();
%
% Returns:
%   repo.root, repo.scripts, repo.scenarios

    % Find this file's location -> repo root
    thisFile = mfilename('fullpath');
    scriptsDir = fileparts(thisFile);
    repoRoot = fileparts(scriptsDir);

    % Define important folders
    repo.root         = repoRoot;
    repo.scripts      = fullfile(repoRoot, "scripts");
    repo.scenarios    = fullfile(repoRoot, "scenarios");

    % Add only folders that exist (so this doesn't break early)
    folders = [
        repo.root
        repo.scripts
        repo.scenarios
    ];

    for k = 1:numel(folders)
        if isfolder(folders(k))
            addpath(folders(k));
        end
    end 

    % Nice-to-have: make the repo root the current folder (optional)
    % cd(repo.root);
end
