clear
clc

dTraining = dir(fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'training', '*h*'); % declare directory
subDirListTraining = fullfile({dTraining.folder}', {dTraining.name}'); % create a sub-directory list
subDirListTraining(~[dTraining.isdir]) = []; %remove non-directories

dTesting = dir(fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'testing', '*h*'); % declare directory
subDirListTesting = fullfile({dTesting.folder}', {dTesting.name}'); % create a sub-directory list
subDirListTesting(~[dTesting.isdir]) = []; %remove non-directories

%********************************************************************************
%*********************************** Training ***********************************
%********************************************************************************

yTraining = cell(13,7);     % declare a cell array to read audio in it, 13 folders x 7 files
ftTraining = cell(13,7);    % declare a cell array to calculate fourier transform in it , 13 folders x 7 files
%loop through folders
for i = 1:length(subDirListTraining)
    fileListTraining= dir(fullfile(subDirListTraining{i}, '*.wav'));
    % Loop through files
    for j = 1:size(fileListTraining,1)
        yTraining{i,j} = audioread(fullfile(fileListTraining(j).folder, fileListTraining(j).name));
        ftTraining{i,j} = abs(fft(yTraining{i,j},128)); 
        ftTraining{i,j} = ftTraining{i,j}(1:64);
        ftTraining{i,j} = sum(findpeaks(ftTraining{i,j}, 'NPeaks', 2));
    end
end
% reading audio process has end

D_mean = mean(cell2mat(ftTraining), 2);
D_min = min(cell2mat(DTraining),[], 2);
D_max = max(cell2mat(DTraining),[], 2);

%********************************************************************************
%*********************************** Testing ************************************
%********************************************************************************

yTesting = cell(13,3);      % declare a cell array to read audio in it, 13 folders x 3 files
ftTesting = cell(13,3);    % declare a cell array to calculate fourier transform in it , 13 folders x 3 files
%loop through folders
for i = 1:length(subDirListTesting)
    fileListTesting= dir(fullfile(subDirListTesting{i}, '*.wav'));
    % Loop through files
    for j = 1:size(fileListTesting,1)
        yTesting{i,j} = audioread(fullfile(fileListTesting(j).folder, fileListTesting(j).name));
        ftTesting{i,j} = abs(fft(yTesting{i,j},128)); 
        ftTesting{i,j} = ftTesting{i,j}(1:64);
        ftTesting{i,j} = sum(findpeaks(ftTesting{i,j}, 'NPeaks', 2));
    end
end
% reading audio process has end

c = 0; % this is just a counter
l = 0;
result = cell(13,39);

for i = 1:length(ftTesting)%length return 13
    % Loop through files
    for j = 1:width(ftTesting)%width return 3
        currentfile = ftTesting{i,j};
        l=l+1;
        for k = 1:13 
            result{k,l} = abs(currentfile - D_mean(k));
        end
        
    end
end

res = cell2mat(result);
[val,loc] = min(res,[],1);

% evaluate the hit and mis in our system
hit=0;
mis=0;
count=0;
for i=1:13   
    for j=1:3 
        count = count + 1;
        if (loc(count) == i)
            hit = hit + 1;
        else
            mis = mis + 1;
        end
        
    end
end

hitRate = hit/39;

