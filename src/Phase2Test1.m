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
        %yTraining{i,j} = yTraining{i,j} - mean(yTraining{i,j});
        ftTraining{i,j} = abs(fft(yTraining{i,j},1024));
        ftTraining{i,j} = ftTraining{i,j}(1:512);
    end
end
% reading audio process has end

DTraining = cell(13,21);    % cell array to put result of distances in it, 13 different sounds, each sound has 21 value (6+5+4+3+2+1)
%calculate distances 
for i = 1:length(ftTraining) % loop through folders, length return 13
    c = 0;                  % This is just a counter to count to 21
    % Loop through files
    for j = 1:width(ftTraining)  % width return 7
        currentfile = ftTraining{i,j};
        for k = j+1:width(ftTraining)
            c = c+1;
            DTraining{i,c} = sqrt(sum((currentfile-ftTraining{i,k}).^2));   % d1 = sqrt(sum((x-y).^2)); 
        end
    end
end

D_mean = mean(cell2mat(DTraining), 2); % calculate mean for every 21 value, so we will have 13 value of mean
D_max = max(cell2mat(DTraining),[], 2);
D_min = min(cell2mat(DTraining),[], 2);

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
        %yTesting{i,j} = yTesting{i,j} - mean(yTesting{i,j});
        ftTesting{i,j} = abs(fft(yTesting{i,j},1024));
        ftTesting{i,j} = ftTesting{i,j}(1:512);
    end
end
% reading audio process has end

c = 0; % this is just a counter
DTesting = cell(13,7); % cell array to put result of distance in it, for each file of testing i will calculate the distance with all training files which are 13 different sounds, each sound has 7 values 
result = cell(13,39);
%calculate distances
for i = 1:length(ftTesting)%length return 13
    % Loop through files
    for j = 1:width(ftTesting)%width return 3
        currentfile = ftTesting{i,j};
        for k = 1:length(DTesting)%length return 13
            for l = 1:width(DTesting)%width return 7
                DTesting{k,l} = sqrt(sum((currentfile-ftTraining{k,l}).^2));
            end
        end
        D_means_testing = mean(cell2mat(DTesting), 2);
        D_min_testing = min(cell2mat(DTesting),[], 2);
        D_max_testing = max(cell2mat(DTesting),[], 2);

        c = c + 1;
        for m = 1:13
            result{m,c} = abs(D_max_testing(m) - D_min(m));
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

%********************************************************************************
%the code below is for testing files from doctor which are in the same directory
%********************************************************************************

yFinalTesting = cell(1,26);     %declare a cell array to read audio in it, 26 files
fileListFinalTesting = dir(fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'FinalTesting', '*.wav');
% Loop through files
for i = 1:size(fileListFinalTesting,1)
    yFinalTesting{1,i} = audioread(fullfile(fileListFinalTesting(i).folder, fileListFinalTesting(i).name));
    yFinalTesting{1,i} = abs(fft(yFinalTesting{1,i},1024));
    yFinalTesting{1,i} = yFinalTesting{1,i}(1:512);
end

c = 0; % this is just a counter
RFinalTesting = cell(13,7); % cell array to put result of cross correlation in it, for each file of testing i will calculate the cross correlleation with all training files which are 13 different sounds, each sound has 7 values 
resultFinalTesting = cell(13,39);
%calculate cross correlation 
for i = 1:length(yFinalTesting) %length return 26
    currentfile = yFinalTesting{i};
    for k = 1:length(RFinalTesting)%length return 13
        for l = 1:width(RFinalTesting)%width return 7
            RFinalTesting{k,l} = sqrt(sum((currentfile-ftTraining{k,l}).^2));
        end
    end
    R_means_FinalTesting = mean(cell2mat(RFinalTesting), 2);
    R_max_FinalTesting = max(cell2mat(RFinalTesting),[], 2);
    R_min_FinalTesting = min(cell2mat(RFinalTesting),[], 2);

    c = c + 1;
    for m = 1:13
        resultFinalTesting{m,c} = abs(R_max_FinalTesting(m) - D_min(m));
    end
end

Finalres = cell2mat(resultFinalTesting);
[value,location] = min(Finalres,[],1);

% print result in terminal
for i=1:26 
   
   switch(location(i))
   case 1
      fprintf('had\n');
   case 2 
      fprintf('hade\n');
   case 3
      fprintf('hard\n');
   case 4
      fprintf('head\n');
   case 5
      fprintf('heard\n');
   case 6 
      fprintf('heed\n');
   case 7
      fprintf('hid\n');
   case 8 
      fprintf('hide\n');
   case 9 
      fprintf('hoard\n');
   case 10 
      fprintf('hod\n');
   case 11 
      fprintf('hood\n');
   case 12 
      fprintf('hudd\n');
   case 13 
      fprintf('whod\n');
   otherwise
      fprintf('Invalid word\n' );
   end

end