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
Features = cell(13,7);    % declare a cell array to pur Feutures in it , 13 folders x 7 files
Means = cell(13,7);
%loop through folders
for i = 1:length(subDirListTraining)
    fileListTraining= dir(fullfile(subDirListTraining{i}, '*.wav'));
    % Loop through files
    for j = 1:size(fileListTraining,1)
        yTraining{i,j} = audioread(fullfile(fileListTraining(j).folder, fileListTraining(j).name));
        Features{i,j} = myMFCC(yTraining{i,j});
        Features{i,j} = Features{i,j}';
        Means{i,j} = kmeans(Features{i,j}, 4);
        %[CC, FBE, frames] = newMFCC(y, fs, 50, 20, 0.97, 1, [40 11025], 20, 13, 22 )
    end
end


%********************************************************************************
%*********************************** Testing ************************************
%********************************************************************************

TMeans = cell(13,3);
yTesting = cell(13,3);      % declare a cell array to read audio in it, 13 folders x 3 files
%loop through folders
for i = 1:length(subDirListTesting)
    fileListTesting= dir(fullfile(subDirListTesting{i}, '*.wav'));
    % Loop through files
    for j = 1:size(fileListTesting,1)
        yTesting{i,j} = audioread(fullfile(fileListTesting(j).folder, fileListTesting(j).name));
        Features{i,j} = myMFCC(yTesting{i,j});
        Features{i,j} = Features{i,j}';
        TMeans{i,j} = kmeans(Features{i,j}, 4);
    end
end



c = 0; % this is just a counter
DTesting = cell(13,7); % cell array to put result of distance in it, for each file of testing i will calculate the distance with all training files which are 13 different sounds, each sound has 7 values 
result = cell(13,39);
%calculate distances
for i = 1:length(yTesting)%length return 13
    % Loop through files
    for j = 1:width(yTesting)%width return 3

        Fcurrentfile = TMeans{i,j};
        %Fcurrentfile = Features{i,j};
        for k = 1:length(DTesting)%length return 13
            for l = 1:width(DTesting)%width return 7
                DTesting{k,l} = dist2(Fcurrentfile, Means{k,l});
                DTesting{k,l} = mean(mean(DTesting{k,l},2));
            end
        end

        D_min_testing = min(cell2mat(DTesting),[], 2);

        c = c + 1;
        for m = 1:13
            result{m,c} = D_min_testing(m);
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
